# ClawCanvas Phase 2: UI 改造说明文档

## 概述

本文档描述了 ClawCode 项目的 **Phase 2 UI 改造**，将原有的单流式终端渲染器升级为
**多视图工作面板（Multi-View Workspace Canvas）**，为 Agent 提供类似 IDE 的操作体验。

**项目代号**: ClawCanvas  
**原作者**: Thanksgiver  
**日期**: 2026-08-12  
**基础项目**: [ultraworkers/claw-code](https://github.com/ultraworkers/claw-code)

---

## 一、改造目标

### 1.1 现状分析

原 ClawCode 采用**单流式渲染**架构：
- 所有输出（对话、工具调用、系统消息）串行写入 `stdout`
- 使用 `TerminalRenderer` 进行 Markdown 渲染 + ANSI 颜色
- 无分区概念，用户无法同时查看文件状态和工具执行历史

### 1.2 改造目标

| 目标 | 描述 |
|------|------|
| **多视图布局** | 支持三种布局模式：单列 / 双栏 / 三栏 |
| **文件树面板** | 实时显示项目文件结构和修改状态 |
| **工具调用链** | 可视化展示工具调用历史与状态 |
| **状态栏** | 底部持久化显示模型/Token/成本信息 |
| **向后兼容** | 默认保持原有行为，新功能是可选的 |

---

## 二、新增文件结构

```
rust/crates/rusty-claude-cli/src/canvas/
├── mod.rs          # 模块入口：Canvas 主控制器 + LayoutMode 枚举
├── file_tree.rs    # 文件树面板实现
├── tool_trace.rs   # 工具调用追踪面板实现
├── status_bar.rs   # 底部状态栏实现
└── panel.rs        # Panel trait 定义
```

### 2.1 文件职责说明

| 文件 | 行数 | 主要职责 |
|------|------|----------|
| `mod.rs` | ~250 | `Canvas` 主结构体，协调所有子面板，管理终端尺寸 |
| `file_tree.rs` | ~180 | `FileTreePanel`：显示项目文件 + 修改指示器 |
| `tool_trace.rs` | ~180 | `ToolTracePanel`：滚动历史记录最近工具调用 |
| `status_bar.rs` | ~120 | `StatusBar`：底部固定状态栏 |
| `panel.rs` | ~20 | `Panel` trait：所有面板的公共接口 |

---

## 三、核心架构设计

### 3.1 布局模式枚举

```rust
pub enum LayoutMode {
    ChatOnly,      // 原有单列模式（默认）
    DualPane,      // 双栏：对话 + 工具链
    FullWorkspace, // 三栏：文件树 | 对话 | 工具链
}
```

### 3.2 共享上下文结构体

```rust
pub struct CanvasContext {
    model: String,           // 当前模型标识
    input_tokens: u64,       // 累积输入 token 数
    output_tokens: u64,      // 累积输出 token 数
    cost_usd: f64,           // 累积成本（美元）
    permission_mode: String, // 权限模式
    modified_files: usize,   // 已修改文件数
    layout: LayoutMode,      // 当前布局
}
```

### 3.3 面板渲染坐标系统

```
终端坐标系：(0,0) = 左上角

三栏布局示例（120列 x 30行终端）：
┌─────────┬──────────────────────────────┬──────────┐ ← y=0
│ 文件树   │ 对话流                        │ 工具链    │
│ (24列)  │  (72列)                       │ (24列)  │
│         │                              │          │
│         │                              │          │
│         │                              │          │
└─────────┴──────────────────────────────┴──────────┘ ← y=28
┌────────────────────────────────────────────────────┐ ← y=29
│ 状态栏: model | tokens | cost | perms | time       │
└────────────────────────────────────────────────────┘
```

---

## 四、与各面板的集成方式

### 4.1 main.rs 集成点

| 集成位置 | 行号范围 | 操作 |
|----------|----------|------|
| 模块声明 | 顶部 | `mod canvas; use canvas::*;` |
| CLI 参数解析 | `parse_args()` | 添加 `--layout` 参数 |
| Session 启动 | `run()` 函数 | 创建 `Canvas` 实例 |
| 工具调用处理 | 12813-12822 | 记录到 `ToolTracePanel` |
| Token 更新 | 12824-12826 | 更新 `CanvasContext` |
| REPL 循环开始 | 循环入口 | 扫描文件树 |
| 斜杠命令 | 命令分发 | 添加 `/layout` 命令 |

### 4.2 关键代码片段

#### 4.2.1 Canvas 初始化（在 `run()` 中）

```rust
let layout_mode = match layout_flag {
    "dual" => LayoutMode::DualPane,
    "full" => LayoutMode::FullWorkspace,
    _ => LayoutMode::ChatOnly,
};

let mut canvas_ctx = CanvasContext {
    model: model_provenance.resolved.clone(),
    layout: layout_mode,
    ..Default::default()
};
let mut canvas = Canvas::new(canvas_ctx);
canvas.enter()?;
```

#### 4.2.2 工具调用追踪（在 `consume_stream()` 中）

```rust
// 工具调用开始时
if let Some(ref mut c) = canvas {
    c.trace_tool_call(&name, &input, "running");
}

// 工具调用完成
if let Some(ref mut c) = canvas {
    let status = if result.is_ok() { "completed" } else { "failed" };
    c.trace_tool_call(&name, &truncate(output, 40), status);
}
```

#### 4.2.3 Token 更新（在 `MessageDelta` 处理中）

```rust
if let Some(ref mut c) = canvas {
    c.update_context(|ctx| {
        ctx.update_token_usage(
            delta.usage.input_tokens,
            delta.usage.output_tokens,
            delta.usage.total_cost_usd,
        );
    });
}
```

---

## 五、新增斜杠命令

### 5.1 `/layout` 命令

```
/layout              # 显示当前布局
/layout chat         # 切换到单列模式
/layout dual         # 切换到双栏模式
/layout full         # 切换到三栏模式
```

### 5.2 快捷键

| 快捷键 | 功能 |
|--------|------|
| `Ctrl+P` | 切换布局（chat → dual → full → chat） |
| `Ctrl+C` | 退出（原有行为不变） |
| `Esc` | 清空侧边面板（可选） |

---

## 六、向后兼容性保证

### 6.1 默认行为不变

- 默认布局为 `ChatOnly`，与原 claw 完全一致
- 未设置 `--layout` 时，Canvas 不介入渲染流程
- 所有现有测试不受影响

### 6.2 小终端降级

当终端宽度 < 80 或高度 < 20 时，自动降级为单列模式，不渲染侧边面板。

### 6.3 JSON 输出模式兼容

当使用 `--output-format json` 时，Canvas 完全禁用，不影响机器可读输出。

---

## 七、扩展点与未来方向

### 7.1 立即可扩展的功能

| 功能 | 所需改动 | 难度 |
|------|----------|------|
| 实时文件变更高亮 | 监听 `inotify`/`ReadDirectoryChangesW` | 中 |
| 工具调用性能计时 | 在 `trace_tool_call` 中加入时间戳 | 低 |
| 成本预测曲线 | 在 StatusBar 中显示成本趋势 | 中 |
| 会话对比视图 | 新建 `DiffPanel` 实现 `Panel` trait | 中 |
| 远程会话监控 | 在 StatusBar 中显示远程节点状态 | 高 |

### 7.2 与 Phase 3+ 的衔接

- **Phase 3 任务编排**：可在 `ToolTracePanel` 中显示任务依赖图
- **Phase 4 Web 面板**：`CanvasContext` 可直接序列化为 JSON 推送到 Web
- **Phase 5 成本分析**：`StatusBar` 的成本数据可直接导出

---

## 八、验证清单

### 8.1 编译验证

```bash
cd rust
cargo build -p rusty-claude-cli
```

### 8.2 单元测试

```bash
cd rust
cargo test -p rusty-claude-cli -- canvas::
```

### 8.3 功能验证

```bash
# 启动默认布局（与原 claw 一致）
./target/debug/claw

# 启动双栏布局
./target/debug/claw --layout dual

# 启动三栏布局
./target/debug/claw --layout full
```

---

## 九、技术栈说明

| 依赖 | 版本 | 用途 |
|------|------|------|
| `crossterm` | 0.28 | 终端控制（光标移动、颜色、清除） |
| `std::io::Write` | - | 面板渲染输出 |

> **注意**：不引入新的外部依赖，完全复用现有 `crossterm` 依赖。

---

## 十、附录：完整集成清单

### 需要修改的文件

| 文件 | 修改类型 | 说明 |
|------|----------|------|
| `rusty-claude-cli/Cargo.toml` | 无修改 | 无需新增依赖 |
| `rusty-claude-cli/src/main.rs` | 新增 + 修改 | 集成 Canvas |
| `rusty-claude-cli/src/canvas/mod.rs` | **新增** | 模块入口 |
| `rusty-claude-cli/src/canvas/file_tree.rs` | **新增** | 文件树面板 |
| `rusty-claude-cli/src/canvas/tool_trace.rs` | **新增** | 工具链面板 |
| `rusty-claude-cli/src/canvas/status_bar.rs` | **新增** | 状态栏 |
| `rusty-claude-cli/src/canvas/panel.rs` | **新增** | Panel trait |

### 不需要修改的文件

- `runtime/` 下所有 crate
- `api/` 下所有 crate
- `commands/` 下所有 crate
- `tools/` 下所有 crate
- `plugins/` 下所有 crate

---

*文档版本: 1.0 | 作者: Thanksgiver | 基于 ClawCode v0.1.3*
