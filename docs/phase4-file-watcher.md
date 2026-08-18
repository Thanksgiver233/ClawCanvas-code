# Phase 4 开发方案：实时文件变更监听

**目标**: 实现文件系统监听，实时更新 FileTreePanel 显示修改状态

---

## 4.1 技术方案

### 4.1.1 依赖选择

使用 `notify` crate（跨平台文件系统事件监听）：
- Windows: ReadDirectoryChangesW API
- Linux: inotify
- macOS: FSEvents

**Cargo.toml 新增依赖**：
```toml
notify = { version = "7", default-features = false, features = ["serde"] }
```

### 4.1.2 架构设计

```
┌─────────────────────────────────────────────────────────────┐
│                      CanvasContext                          │
│  - file_watch_handle: Option<FileWatcherHandle>              │
│  - modified_files: HashMap<PathBuf, bool>                    │
│  - watch_paths: Vec<PathBuf>                                 │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    FileWatcher (新模块)                       │
│  - spawn(): 启动后台监听任务                                  │
│  - watch(path): 添加监听路径                                  │
│  - event_rx: Receiver<FileEvent>                             │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                  FileTreePanel 更新                         │
│  - on_file_event(event): 接收事件并更新状态                   │
│  - debounced_refresh(): 防抖刷新（300ms）                     │
│  - render_with_highlights(): 高亮修改文件                     │
└─────────────────────────────────────────────────────────────┘
```

### 4.1.3 核心数据结构

```rust
/// 文件事件类型
#[derive(Debug, Clone)]
pub struct FileEvent {
    pub path: PathBuf,
    pub event_type: FileEventType,
    pub timestamp: SystemTime,
}

pub enum FileEventType {
    Create,
    Modify,
    Delete,
    Rename,
}

/// 文件监听器句柄
pub struct FileWatcher {
    inner: Arc<Mutex<FileWatcherInner>>,
    event_tx:mpsc::Sender<FileEvent>,
    event_rx: RefCell<Option<mpsc::Receiver<FileEvent>>>,
}

struct FileWatcherInner {
    watcher: Option<notify::Watcher>,
    pending_watches: Vec<PathBuf>,
}
```

---

## 4.2 实现步骤

### Step 1: 添加依赖和基础结构

1. 在 `Cargo.toml` 添加 `notify` 依赖
2. 创建 `file_watcher.rs` 模块
3. 定义核心数据结构
4. 实现基本的 Watcher 启动/停止

### Step 2: 集成到 Canvas

1. 修改 `CanvasContext` 添加文件监听字段
2. 在 `Canvas` 中添加文件监听初始化
3. 实现事件接收循环

### Step 3: 更新 FileTreePanel

1. 添加修改状态映射 `HashMap<PathBuf, bool>`
2. 实现防抖刷新逻辑
3. 渲染时高亮修改文件（绿色标记）

### Step 4: 防抖优化

1. 使用 `tokio::time::sleep` 实现防抖
2. 避免频繁事件导致性能问题
3. 批量合并相同文件的变化

### Step 5: 测试验证

1. 单元测试：文件事件处理
2. 集成测试：监听实际目录变化
3. 性能测试：大量文件变化时的稳定性

---

## 4.3 文件清单

### 新增文件
- `rust/crates/rusty-claude-cli/src/file_watcher.rs` - 文件监听器核心实现
- `docs/phase4-file-watcher.md` - 本方案文档

### 修改文件
- `rust/crates/rusty-claude-cli/Cargo.toml` - 添加 notify 依赖
- `rust/crates/rusty-claude-cli/src/canvas/mod.rs` - 集成文件监听
- `rust/crates/rusty-claude-cli/src/canvas/file_tree.rs` - 高亮修改文件
- `rust/crates/rusty-claude-cli/src/main.rs` - 启动文件监听器

---

## 4.4 关键代码示例

### 文件监听器启动

```rust
impl FileWatcher {
    pub fn spawn(cwd: &Path) -> Result<Self, notify::Error> {
        let (event_tx, event_rx) = mpsc::channel();
        
        let mut watcher = notify::RecommendedWatcher::new(
            move |res| {
                for event in res {
                    if let Ok(e) = event {
                        let _ = event_tx.send(FileEvent {
                            path: e.paths[0].clone(),
                            event_type: map_notify_event(&e.kind),
                            timestamp: SystemTime::now(),
                        });
                    }
                }
            },
            notify::Config::default(),
        )?;
        
        watcher.watch(cwd, notify::RecursiveMode::Recursive)?;
        
        Ok(Self {
            // ...
        })
    }
}
```

### FileTreePanel 高亮

```rust
impl FileTreePanel {
    pub fn mark_modified(&mut self, path: &Path) {
        self.modified_files.insert(path.to_path_buf(), true);
    }
    
    pub fn render_with_highlights(
        &self,
        out: &mut impl Write,
        // ...
    ) -> io::Result<()> {
        for (path, is_modified) in &self.files {
            let color = if is_modified {
                Color::Green
            } else {
                Color::White
            };
            // 渲染文件路径，带颜色标记
        }
        Ok(())
    }
}
```

---

## 4.5 验证标准

- [ ] `cargo check` 通过
- [ ] `cargo test` 通过（包括新的文件监听测试）
- [ ] 修改文件后 FileTreePanel 实时更新
- [ ] 删除文件后自动移除显示
- [ ] 创建文件后自动添加显示
- [ ] 防抖生效（快速连续修改不卡顿）
- [ ] 无内存泄漏（Stop 后监听器清理）

---

## 4.6 风险评估

| 风险 | 等级 | 缓解措施 |
|------|------|----------|
| 监听大项目时性能问题 | 中 | 防抖 + 限制递归深度 |
| Windows 文件锁定 | 低 | 忽略 AccessDenied 错误 |
| 虚拟文件系统误报 | 低 | 过滤 `.git`、`node_modules` 等目录 |

---

## 4.7 下一步计划

完成后进入 **Phase 5: 高级功能扩展**
- 工具调用耗时显示
- 成本预测曲线
- 会话对比视图

---

*文档版本: 1.0 | 作者: Thanksgiver | 日期: 2026-08-17*
