# ClawCanvas Phase 进度记录

**项目代号**: ClawCanvas  
**作者**: Thanksgiver  
**基础项目**: [ultraworkers/claw-code](https://github.com/ultraworkers/claw-code)  
**创建日期**: 2026-08-12  

---

## Phase 1: 项目深度分析 ✅

**完成日期**: 2026-08-12  
**状态**: 已完成  

### 分析内容
- 项目技术栈: Rust workspace，11个crate，总代码量3.7MB
- 核心crate结构:
  - `rusty-claude-cli`: CLI主入口 (3.2MB)
  - `runtime`: 运行时核心 (150KB)
  - `api`: API提供者适配 (80KB)
  - `commands`: 命令处理 (50KB)
  - `tools`: 工具函数库 (30KB)
  - `plugins`: 插件系统 (20KB)
  - 其他辅助crate
- 依赖管理: cargo workspace，主要依赖crossterm 0.28 (终端控制)
- UI渲染架构: 单流式TerminalRenderer，无分面概念

### 关键发现
1. **UI渲染位置**: `rusty-claude-cli/src/render.rs` 是主要渲染逻辑
2. **终端控制**: 已使用crossterm库，支持raw mode、光标控制、颜色
3. **无新增依赖需求**: Canvas改造可完全复用现有依赖
4. **向后兼容性强**: 现有代码模块化良好，易于插拔

---

## Phase 2: UI改造 - 多视图工作面板 (Canvas) ✅

**完成日期**: 2026-08-12  
**状态**: 代码已创建，待验证  
**Tag**: `phase2-code-ready` (待验证通过后打tag)

### 已完成工作

#### 2.1 新增文件结构
```
rust/crates/rusty-claude-cli/src/canvas/
├── mod.rs          # Canvas主控器 + LayoutMode枚举 + CanvasContext (15.5KB, 386行)
├── file_tree.rs    # 文件树面板 (6.4KB, 201行)
├── tool_trace.rs   # 工具调用追踪面板 (8.2KB)
├── status_bar.rs   # 底部状态栏 (3.9KB)
├── panel.rs        # Panel trait定义 (562B)
└── integration_guide.rs  # 8步集成指南 (7.9KB)
```

#### 2.2 文档产出
- `docs/canvas-ui-redesign.md` (8.9KB) - 完整设计方案（Markdown）
- `docs/canvas-ui-redesign.docx` (39KB) - 完整设计方案（Word版本）
- README.md已更新，添加ClawCanvas Phase 2章节

#### 2.3 核心设计亮点
1. **三种布局模式**:
   - `ChatOnly` (默认): 与原claw完全一致
   - `DualPane`: 对话 + 工具追踪
   - `FullWorkspace`: 文件树 | 对话 | 工具追踪

2. **共享上下文结构**:
   ```rust
   pub struct CanvasContext {
       model: String,
       input_tokens: u64,
       output_tokens: u64,
       cost_usd: f64,
       permission_mode: String,
       modified_files: usize,
       layout: LayoutMode,
   }
   ```

3. **零新增依赖**: 仅使用现有crossterm 0.28

4. **智能降级**: 终端<80宽或<20高自动退回单列

5. **JSON输出兼容**: `--output-format json`时自动禁用Canvas

#### 2.4 包含的测试
- `layout_mode_names()` - 布局模式名称验证
- `context_updates_tokens()` - Token更新验证
- `context_bumps_modified_files()` - 修改文件计数验证
- `compute_column_widths_full_workspace()` - 全工作空间布局验证
- `compute_column_widths_dual_pane()` - 双面板布局验证
- `format_number_*` - 数字格式化测试 (status_bar.rs)
- `time_string_format()` - 时间字符串格式测试 (status_bar.rs)

### 待完成验证

#### 验证步骤
```bash
# 1. 编译检查
cd rust && cargo check -p rusty-claude-cli

# 2. 运行canvas模块测试
cd rust && cargo test -p rusty-claude-cli -- canvas::

# 3. 格式检查
cd rust && cargo fmt -- --check

# 4. Clippy检查
cd rust && cargo clippy -p rusty-claude-cli --all-targets -- -D warnings
```

#### 集成验证（Phase 3前）
- 按`integration_guide.rs`的8个步骤将Canvas集成到main.rs
- 验证`--layout` CLI参数解析
- 验证Canvas在三种布局模式下的渲染效果
- 验证快捷键`Ctrl+P`切换布局
- 验证JSON输出模式下Canvas被禁用

### 下一步
→ **Phase 2.5**: 执行上述验证步骤，确保所有测试通过  
→ 验证通过后打tag: `git tag phase2-ui-redesign-complete`  
→ **Phase 3**: 将Canvas集成到main.rs（按integration_guide.rs执行）

---

## Phase 3: Canvas集成到主程序 (待开始)

**计划内容**:
1. 按integration_guide.rs的8步执行main.rs修改
2. 添加`--layout` CLI参数
3. 在run()函数中创建Canvas实例
4. 挂钩工具调用到trace面板
5. 在MessageDelta中更新token使用
6. 添加渲染循环
7. 添加`/layout`斜杠命令
8. 会话启动时自动发现文件

**验证标准**:
- 编译通过
- 所有现有测试不回归
- 三种布局模式可切换
- JSON输出模式正常

---

## Phase 4: 实时文件变更监听 (待开始)

**计划内容**:
- 添加inotify (Linux) / ReadDirectoryChangesW (Windows)监听
- 文件修改时高亮显示在FileTreePanel
- 性能优化：防抖处理，避免频繁刷新

**验证标准**:
- 文件修改后面板实时更新
- 无明显性能损耗
- Windows/Linux双平台兼容

---

## Phase 5: 高级功能扩展 (待开始)

**计划内容**:
1. 工具调用耗时显示
2. 成本预测曲线
3. 会话对比视图
4. 远程会话监控

---

## 开发原则

1. **每阶段验证**: 每个Phase完成后必须通过编译和测试才能进入下一阶段
2. **Tag标记**: 每个Phase验证通过后打git tag记录
3. **向后兼容**: 新功能默认关闭，不影响原有行为
4. **零新增依赖**: 优先复用现有依赖，避免引入新依赖
5. **文档同步**: 代码变更同步更新文档

---

*最后更新: 2026-08-12*
