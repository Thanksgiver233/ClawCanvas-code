# ClawCanvas / ClawCanvas

> **EN**: An innovative terminal UI layer for AI coding assistants, featuring split-pane layouts and real-time tool visualization.  
> **中文**: 为 AI 编码助手提供的创新终端 UI 层，支持分屏布局和实时工具可视化。

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Rust](https://img.shields.io/badge/Rust-1.75+-orange.svg)](https://www.rust-lang.org)

---

## Overview / 项目概述

**English:**
ClawCanvas is a creative fork of [ultraworkers/claw-code](https://github.com/ultraworkers/claw-code) that adds a modern, split-pane terminal UI to the existing AI coding assistant. It was developed by Thanksgiver as a portfolio piece for Agent-related positions in the tech industry.

The project demonstrates advanced Rust programming skills, terminal UI design, and system architecture capabilities. All new features from Phase 2-5 were implemented with zero additional external dependencies, using only the Rust standard library and existing crates.

**中文:**
ClawCanvas 是对 [ultraworkers/claw-code](https://github.com/ultraworkers/claw-code) 的创意分叉，为现有的 AI 编码助手添加了现代化的分屏终端 UI。本项目由 Thanksgiver 开发，作为申请 Agent 相关技术岗位的求职作品集。

项目展示了高级 Rust 编程技能、终端 UI 设计和系统架构能力。Phase 2-5 的所有新功能均采用零额外外部依赖实现，仅使用 Rust 标准库和现有 crates。

---

## Key Features / 核心特性

### Multi-Layout Canvas UI / 多布局 Canvas UI

| Feature / 功能 | Description / 描述 |
|----------------|-------------------|
| **Three Layout Modes** / 三种布局模式 | Chat-only, Dual-pane, Full-workspace / 单列、双栏、三栏 |
| **Real-time File Tree** / 实时文件树 | Shows workspace files with modification indicators / 显示工作区文件及修改状态 |
| **Tool Call History** / 工具调用历史 | Tracks and visualizes tool execution / 追踪并可视化工具执行 |
| **Execution Duration** / 执行耗时 | Color-coded timing display (green <1s, yellow 1-5s, red >5s) / 颜色编码耗时显示 |
| **Cost Trend Chart** / 成本趋势图 | ASCII art visualization of spending patterns / ASCII 艺术成本图表 |
| **Session Comparison** / 会话对比 | Side-by-side diff of session statistics / 并排对比会话统计 |

### Layout Modes / 布局模式

```bash
# Default: Single column (backward compatible) / 默认：单列（向后兼容）
claw

# Two-panel layout: Chat + Tool trace / 双栏布局：聊天 + 工具追踪
claw --layout dual-pane

# Three-panel layout: Files | Chat | Tools / 三栏布局：文件 | 聊天 | 工具
claw --layout full-workspace
```

### Slash Commands / 斜杠命令

```
/help          Show available commands / 显示可用命令
/layout <mode> Switch layout mode / 切换布局模式
/clear         Clear the conversation / 清空对话
/status        Show current session status / 显示当前会话状态
/sessions      Save and compare sessions / 保存并对比会话
/exit          Exit the application / 退出应用
```

---

## Installation / 安装

### Prerequisites / 前置要求

- Rust 1.75+ toolchain / Rust 1.75+ 工具链
- Git / Git
- A terminal with 256-color support (Windows Terminal, iTerm2, etc.) / 支持 256 色的终端

### Build from Source / 从源码构建

```bash
# Clone the repository / 克隆仓库
git clone https://github.com/Thanksgiver233/claw-canvas.git
cd claw-canvas

# Build the project / 构建项目
cd rust && cargo build --release

# Run the application / 运行应用
./target/release/claw --layout full-workspace
```

### Quick Start / 快速开始

```bash
# On Windows / 在 Windows 上
cd D:\claw-code-main\claw-code-main\rust
cargo run --bin claw -- --layout full-workspace
```

---

## Project Structure / 项目结构

```
claw-canvas/
├── src/                      # 源代码 / Source code
│   ├── canvas/              # Canvas UI 模块 / Canvas UI modules
│   │   ├── mod.rs           # 主控制器 (360行) / Main controller
│   │   ├── file_tree.rs     # 文件树面板 / File tree panel
│   │   ├── tool_trace.rs    # 工具追踪面板 / Tool trace panel
│   │   ├── tool_duration.rs # 工具耗时面板 / Duration tracking panel
│   │   ├── cost_chart.rs    # 成本图表面板 / Cost chart panel
│   │   ├── session_diff.rs  # 会话对比面板 / Session diff panel
│   │   ├── status_bar.rs    # 状态栏 / Status bar
│   │   └── panel.rs         # Panel trait 定义 / Panel trait definition
│   ├── file_watcher.rs      # 文件监听器 / File watcher
│   ├── main.rs              # CLI 入口 / CLI entry point
│   └── input.rs             # REPL 实现 / REPL implementation
├── docs/                     # 开发文档 / Documentation
├── tests/                    # 测试代码 / Tests
├── README.md                 # 项目说明 / Project overview
├── LICENSE                   # MIT 许可证
├── BUILD.md                  # 构建指南 / Build guide
└── Cargo.toml               # Rust 配置 / Rust configuration
```

---

## Technical Details / 技术细节

### Architecture / 架构

- **Zero external dependencies** for new features / 新功能零额外依赖
- **Cross-platform** compatible (Windows, Linux, macOS) / 跨平台兼容
- **Modular design** with clear separation of concerns / 模块化设计
- **Backward compatible** with original claw behavior / 向后兼容

### Stack / 技术栈

| Component / 组件 | Technology / 技术 |
|------------------|-------------------|
| Language / 语言 | Rust 1.75+ |
| Terminal UI / 终端 UI | crossterm 0.28 |
| Async Runtime / 异步运行时 | tokio |
| REPL / 命令行编辑 | rustyline 15 |
| Serialization / 序列化 | serde + serde_json |

### Testing / 测试

```bash
# Run all tests / 运行所有测试
cargo test -p rusty-claude-cli

# Run canvas-specific tests / 运行 Canvas 测试
cargo test -p rusty-claude-cli -- canvas

# Run file watcher tests / 运行文件监听测试
cargo test -p rusty-claude-cli -- file_watcher
```

**Test Coverage / 测试覆盖:**
- 22 unit tests / 22 个单元测试
- All passing / 全部通过
- Core functionality covered / 覆盖核心功能

---

## Development / 开发

### Adding New Panels / 添加新面板

```rust
// Example: Add a new panel / 示例：添加新面板
pub struct MyNewPanel {
    // Your fields / 你的字段
}

impl Panel for MyNewPanel {
    fn render(&self, out: &mut impl Write, ...) -> io::Result<()> {
        // Implementation / 实现
    }
}
```

### Extending Functionality / 扩展功能

The modular architecture allows easy extension: / 模块化架构便于扩展：

```rust
// Integration example / 集成示例
canvas.trace_tool_call("bash", "ls -la", "running");
canvas.complete_tool_call();
```

---

## Author / 作者

**Thanksgiver233** / **作者**

- GitHub: [@Thanksgiver233](https://github.com/Thanksgiver233)
- Focus: AI coding assistants, terminal UIs, Rust systems programming / 专注领域：AI 编码助手、终端 UI、Rust 系统编程
- Background: Graduate student specializing in Agent systems / 背景：Agent 系统方向研究生

---

## License / 许可证

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.  
本项目采用 MIT 许可证 - 详见 [LICENSE](LICENSE) 文件。

---

## Acknowledgments / 致谢

- [ultraworkers/claw-code](https://github.com/ultraworkers/claw-code) - Original project / 原始项目
- [crossterm](https://github.com/crossterm-rs/crossterm) - Terminal manipulation / 终端操作库
- [rustyline](https://github.com/nicolaas/rustyline) - REPL functionality / REPL 功能

---

## Roadmap / 路线图

- [x] Phase 1: Project analysis / 项目分析
- [x] Phase 2: Canvas UI redesign / Canvas UI 重构
- [x] Phase 3: Integration with main program / 主程序集成
- [x] Phase 4: Real-time file watcher / 实时文件监听
- [x] Phase 5: Advanced features / 高级功能
- [ ] Phase 6: Remote monitoring via WebSocket / WebSocket 远程监控
- [ ] Phase 7: Plugin system / 插件系统
- [ ] Phase 8: Theming and customization / 主题定制

---

**Version:** 1.0.0 | **版本:** 1.0.0  
**Last Updated:** 2026-08-18 | **最后更新:** 2026-08-18
