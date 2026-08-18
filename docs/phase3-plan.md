# Phase 3 开发方案：Canvas UI 完整集成

**目标**: 将 Canvas UI 模块完整集成到 main.rs，保留原有 CLI 功能

---

## Phase 3.1: 分析现有 main.rs

需要先了解原有 main.rs 的功能结构，然后决定如何集成 Canvas。

**步骤**:
1. 读取现有 main.rs（如果存在）
2. 或者使用 integration_guide.rs 中的指导
3. 确定需要保留的功能模块

---

## Phase 3.2: 创建完整的 main.rs

**关键功能**:
1. CLI 参数解析（保留原有 + 新增 --layout）
2. Canvas 初始化（根据终端大小选择布局）
3. 交互式 REPL 循环
4. MCP 工具调用集成
5. 信号处理（Ctrl+C 退出）
6. Canvas 清理（退出时恢复终端）

**设计要点**:
- 默认使用 ChatOnly 布局（向后兼容）
- 支持 `--layout dual-pane` 和 `--layout full-workspace`
- 终端 < 80x20 时自动降级到 ChatOnly
- 使用 crossterm 的 Scoped guards 管理 raw mode

---

## Phase 3.3: 更新文档

1. 更新 README.md
   - 添加 Canvas UI 说明
   - 添加布局切换命令
   - 添加截图（如果有）

2. 更新 AGENTS.md
   - 添加 Canvas 模块的使用说明
   - 更新编译命令

---

## Phase 3.4: 测试验证

1. 运行 cargo check
2. 运行 cargo test
3. 手动测试三种布局模式
4. 测试小终端降级
5. 测试 Ctrl+C 退出

---

## 文件清单

### 需要修改
- `rust/crates/rusty-claude-cli/src/main.rs` - 完整集成

### 需要新增
- `docs/phase3-integration-report.md` - 集成报告

### 保持不变
- `rust/crates/rusty-claude-cli/src/canvas/*` - Canvas 模块
- `docs/canvas-ui-redesign.md` - 设计规格
- `docs/phase*.md` - 进度文档

---

## 风险评估

| 风险 | 等级 | 缓解措施 |
|------|------|----------|
| 破坏原有 CLI 功能 | 高 | 保留原有 main.rs 备份，分步测试 |
| 终端兼容性 | 中 | 添加终端大小检测，自动降级 |
| 信号处理 | 中 | 使用 tokio::signal，确保清理 |
| 内存安全 | 低 | Canvas 使用所有权模型 |

---

## 成功标准

- [ ] cargo check 通过
- [ ] cargo test 通过
- [ ] 三种布局模式正常工作
- [ ] 小终端自动降级
- [ ] Ctrl+C 正确退出
- [ ] README.md 已更新
- [ ] Git commit 成功
- [ ] Tag phase3-complete 创建
