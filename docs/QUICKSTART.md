# ClawCanvas 开发快速参考

**作者**: Thanksgiver  
**最后更新**: 2026-08-12  

---

## 当前状态

**Phase 2 代码已完成**，待验证。

### 已完成
- [x] Phase 1: 项目深度分析
- [x] Phase 2.1: 创建canvas/模块（6个源文件）
- [x] Phase 2.2: 创建文档（markdown + Word）
- [x] Phase 2.3: 更新README.md
- [x] Phase 2.4: 创建进度记录

### 待完成
- [ ] Phase 2.5: 验证测试通过
- [ ] Phase 3: Canvas集成到main.rs
- [ ] Phase 4: 实时文件变更监听
- [ ] Phase 5: 高级功能扩展

---

## 下一步行动

### Phase 2.5 验证步骤

```bash
# 1. 编译检查
cd D:\claw-code-main\claw-code-main\rust
cargo check -p rusty-claude-cli

# 2. 运行canvas模块测试
cargo test -p rusty-claude-cli -- canvas::

# 3. 格式检查
cargo fmt -- --check

# 4. Clippy检查（注意：已知commands crate有pre-existing警告）
cargo clippy -p rusty-claude-cli --all-targets -- -D warnings

# 5. 如果全部通过，打tag
git tag phase2-ui-redesign-complete
```

### 预期结果
- 编译无错误
- 7个单元测试通过
- 无格式问题
- Clippy无新警告（忽略commands crate的pre-existing问题）

---

## 关键文件位置

### Canvas源码
```
rust/crates/rusty-claude-cli/src/canvas/
├── mod.rs              # 主控制器 (15.5KB, 386行)
├── file_tree.rs        # 文件树面板 (6.4KB)
├── tool_trace.rs       # 工具追踪面板 (8.2KB)
├── status_bar.rs       # 状态栏 (3.9KB)
├── panel.rs            # Panel trait (562B)
└── integration_guide.rs # 集成指南 (7.9KB)
```

### 文档
```
docs/
├── canvas-ui-redesign.md    # 完整设计方案 (8.9KB)
├── canvas-ui-redesign.docx  # Word版本 (39KB)
└── phase-progress.md        # 阶段进度记录 (本文件应同步更新)
```

### 集成入口
```
rust/crates/rusty-claude-cli/src/main.rs
- Line ~55: 添加 mod canvas; use canvas::*;
- Line ~12813: 挂钩工具调用
- Line ~12824: 更新token使用
- 添加 --layout CLI参数
```

---

## Phase 2 核心设计

### 布局模式
```rust
pub enum LayoutMode {
    ChatOnly,      // 默认，与原claw一致
    DualPane,      // 对话 + 工具追踪
    FullWorkspace, // 文件树 | 对话 | 工具追踪
}
```

### CLI使用
```bash
./target/debug/claw                    # 默认ChatOnly
./target/debug/claw --layout dual      # 双面板
./target/debug/claw --layout full      # 全工作空间
./target/debug/claw --output-format json  # Canvas自动禁用
```

### 快捷键
| 按键 | 功能 |
|------|------|
| Ctrl+P | 切换布局模式 |
| Ctrl+C | 退出 |

---

## 向后兼容性保证

1. **默认行为不变**: ChatOnly模式与原claw完全一致
2. **零新增依赖**: 仅使用现有crossterm 0.28
3. **智能降级**: 终端<80宽或<20高自动退回单列
4. **JSON兼容**: `--output-format json`时Canvas完全禁用

---

## 常见问题

### Q: 为什么不用新的终端库？
A: crossterm 0.28已经足够，引入新依赖会增加维护成本和兼容性风险。

### Q: Canvas会替换现有的TerminalRenderer吗？
A: 不会。Canvas是opt-in功能，默认关闭，不影响现有渲染流程。

### Q: 如何禁用Canvas？
A: 不传递`--layout`参数，或使用默认的ChatOnly模式。

---

## 开发原则

1. **每阶段验证**: 代码完成后必须通过编译和测试
2. **Tag标记**: 验证通过后打git tag记录
3. **文档同步**: 代码变更同步更新README和文档
4. **向后兼容**: 新功能默认关闭，不影响原有行为

---

*此文件为开发快速参考，详细设计请查看 docs/canvas-ui-redesign.md*
