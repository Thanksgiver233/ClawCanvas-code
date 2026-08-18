# SRC README / 源码说明

This directory contains the complete source code for ClawCanvas, a terminal UI enhancement for AI coding assistants.  
本目录包含 ClawCanvas 的完整源代码，这是一个为 AI 编码助手提供的终端 UI 增强工具。

## Source Tree / 源码树

```
src/
├── canvas/                    # Canvas UI 模块 (Phase 2-5)
│   ├── mod.rs                # 主控制器 - 360 行
│   ├── file_tree.rs          # 文件树面板 - 223 行
│   ├── tool_trace.rs         # 工具历史面板 - 181 行
│   ├── tool_duration.rs      # 耗时追踪面板 - 231 行
│   ├── cost_chart.rs         # 成本可视化面板 - 209 行
│   ├── session_diff.rs       # 会话对比面板 - 252 行
│   ├── status_bar.rs         # 状态栏 - 119 行
│   ├── panel.rs              # Panel trait 定义 - 19 行
│   └── integration_guide.rs  # 集成指南 - 106 行
├── file_watcher.rs           # 文件系统监控 - 220 行
├── main.rs                   # CLI 入口 - 387 行
├── input.rs                  # REPL 实现 - 282 行
├── init.rs                   # 初始化 - 561 行
├── render.rs                 # 渲染工具 - 968 行
└── setup_wizard.rs           # 设置向导 - 257 行
```

## Module Descriptions / 模块说明

### canvas/mod.rs (Main Controller / 主控制器)
The central Canvas struct that coordinates all panels. Implements:  
核心 Canvas 结构体，协调所有面板。实现：
- Layout mode switching (ChatOnly, DualPane, FullWorkspace) / 布局模式切换
- Terminal size detection and fallback / 终端尺寸检测和回退
- Panel rendering orchestration / 面板渲染编排
- Context updates for token/cost tracking / Token/成本追踪上下文更新

### canvas/file_tree.rs / 文件树面板
Displays workspace files in a tree structure with:  
以树形结构显示工作区文件：
- File modification indicators (*) / 文件修改指示器
- Directory collapsing/expanding / 目录折叠/展开
- Real-time updates via FileWatcher integration / 通过 FileWatcher 集成实时更新

### canvas/tool_trace.rs / 工具历史面板
Shows recent tool call history with:  
显示最近工具调用历史：
- Status indicators (✓ completed, ● running, ✗ failed) / 状态指示器
- Timestamp display / 时间戳显示
- Configurable entry limit (default: 20) / 可配置的条目限制

### canvas/tool_duration.rs / 耗时追踪面板
Tracks execution time for tool calls:  
追踪工具调用的执行时间：
- Duration calculation using std::time::Instant / 使用 std::time::Instant 计算耗时
- Color-coded display (green <1s, yellow 1-5s, red >5s) / 颜色编码显示
- Automatic entry management (max 15) / 自动管理条目

### canvas/cost_chart.rs / 成本可视化面板
Visualizes cost trends over time:  
可视化成本趋势：
- ASCII art line chart / ASCII 艺术折线图
- Automatic data point collection / 自动数据点收集
- Cost range scaling / 成本范围缩放
- Maximum 30 data points / 最多 30 个数据点

### canvas/session_diff.rs / 会话对比面板
Compares sessions side-by-side:  
并排比较会话：
- Session snapshot saving / 会话快照保存
- Statistical comparison (tokens, cost, files) / 统计比较
- Diff highlighting for differences / 差异高亮显示
- Session history (last 10) / 会话历史

### canvas/status_bar.rs / 状态栏
Persistent bottom bar showing:  
持久化底部状态栏：
- Model identifier / 模型标识
- Token counts (input/output) / Token 数量
- Cost estimate in USD / 美元成本估算
- Permission mode / 权限模式
- Current time / 当前时间

### file_watcher.rs / 文件系统监控
Cross-platform file monitoring:  
跨平台文件监控：
- Polling-based implementation (no external deps) / 轮询实现
- Exclusion patterns (.git, node_modules, target) / 排除模式
- Configurable poll interval (default: 500ms) / 可配置轮询间隔
- Depth limiting (default: 3 levels) / 深度限制

## Dependencies / 依赖

All new features use only existing dependencies:  
所有新功能仅使用现有依赖：
- `crossterm 0.28` - Terminal control / 终端控制
- `tokio` - Async runtime / 异步运行时
- `serde` - Serialization / 序列化
- `rustyline 15` - REPL editing / REPL 编辑

No new external crates were added for Phase 2-5 features.  
Phase 2-5 功能未添加新的外部 crate。

## Testing / 测试

Each module includes unit tests:  
每个模块都包含单元测试：
- `canvas/tool_duration.rs`: 4 tests / 4 个测试
- `canvas/cost_chart.rs`: 3 tests / 3 个测试
- `canvas/session_diff.rs`: 2 tests / 2 个测试
- `canvas/tool_trace.rs`: 4 tests / 4 个测试
- `canvas/mod.rs`: 5 tests / 5 个测试

Total: 18 unit tests covering core functionality.  
总计：18 个单元测试，覆盖核心功能。

## Usage Examples / 使用示例

### Basic Usage / 基本用法
```rust
use crate::canvas::{Canvas, CanvasContext, LayoutMode};

let ctx = CanvasContext {
    model: "claude-sonnet-4-6".to_string(),
    layout: LayoutMode::FullWorkspace,
    ..Default::default()
};

let mut canvas = Canvas::new(ctx);
canvas.enter()?;
canvas.render(&mut stdout())?;
```

### Tool Call Tracking / 工具调用追踪
```rust
// Start tracking / 开始追踪
canvas.trace_tool_call("bash", "ls -la", "running");

// Complete after operation / 操作完成后完成
canvas.complete_tool_call();
// or on error: / 或在错误时：
canvas.fail_tool_call();
```

### Session Management / 会话管理
```rust
// Save current session / 保存当前会话
let id1 = canvas.save_session();

// ... do some work ...

// Save another session / 保存另一个会话
let id2 = canvas.save_session();

// Compare / 比较
canvas.set_sessions(&id1, &id2);
```

## Version History / 版本历史

- **v1.0.0** (2026-08-18): Initial release with Phase 1-5 features / 初始发布，包含 Phase 1-5 功能
  - Canvas UI system with 3 layout modes / 3 种布局模式的 Canvas UI 系统
  - Real-time file monitoring / 实时文件监控
  - Tool duration tracking / 工具耗时追踪
  - Cost trend visualization / 成本趋势可视化
  - Session comparison / 会话对比

## License / 许可证

MIT License - See LICENSE file for details.  
MIT 许可证 - 详见 LICENSE 文件。

## Author / 作者

Thanksgiver - Graduate Student, Agent Systems Research  
Thanksgiver - Agent 系统研究研究生
