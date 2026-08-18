# Phase 5: 高级功能开发方案

**项目**: ClawCanvas  
**作者**: Thanksgiver  
**日期**: 2026-08-18  
**阶段**: Phase 5 - 高级功能扩展

---

## 一、Phase 5 目标

在Phase 4（实时文件监听）基础上，实现三个高级UI功能：

1. **工具调用耗时显示** - 在ToolTracePanel中显示每次调用的执行时长
2. **成本预测曲线** - 在StatusBar或新面板中显示成本趋势图
3. **会话对比视图** - 新增DiffPanel模块，支持多会话对比

---

## 二、技术方案

### 2.1 工具耗时显示

**方案**: 修改ToolTracePanel，添加时间戳字段

```rust
struct TraceEntry {
    tool_name: String,
    description: String,
    status: ToolStatus,
    timestamp: Instant,  // 新增
}

impl TraceEntry {
    fn duration_str(&self) -> String {
        // 格式化为 "2.5s" 或 "500ms"
    }
}
```

**渲染示例**:
```
┌[Tools]──────────────────────────────────────────────┐
│ ✓ write_file src/main.rs    2.5s                   │
│ ● read_file Cargo.toml      ...                    │
│ ✓ bash cargo build         15.2s                   │
└────────────────────────────────────────────────────┘
```

### 2.2 成本预测曲线

**方案**: 新增CostChartPanel模块

```rust
pub struct CostChartPanel {
    data_points: Vec<(u64, f64)>,  // (timestamp, cost_usd)
    max_points: usize,
}

impl CostChartPanel {
    pub fn add_point(&mut self, timestamp: u64, cost: f64) {
        // 添加数据点，限制最大数量
    }
    
    pub fn render(&self, ...) -> io::Result<()> {
        // 绘制ASCII折线图
    }
}
```

**渲染示例**:
```
┌[Cost Trend]────────────────────────────────────────┐
│ $0.003 ●                                          │
│        ●                                          │
│     ●                                              │
│  ●                                                 │
└────────────────────────────────────────────────────┘
```

### 2.3 会话对比视图

**方案**: 新增SessionDiffPanel模块

```rust
pub struct SessionSummary {
    pub id: String,
    pub tokens_input: u64,
    pub tokens_output: u64,
    pub cost_usd: f64,
    pub modified_files: usize,
}

pub struct SessionDiffPanel {
    session_a: Option<SessionSummary>,
    session_b: Option<SessionSummary>,
}
```

**渲染示例**:
```
┌[Session Diff]──────────────────────────────────────┐
│  session_1 | session_2                             │
│  ──────────┼──────────────                         │
│  claude-3  │ claude-3     ← 相同 (白色)           │
│  50K tok   │ 120K tok   ← 不同 (黄色)            │
│  $0.03     │ $0.08     ← 不同 (黄色)             │
│  5 files   │ 12 files   ← 不同 (黄色)            │
└────────────────────────────────────────────────────┘
```

---

## 三、实现步骤

### Step 1: 工具耗时（预计2小时）

1. 修改 `tool_trace.rs`:
   - 在 `TraceEntry` 中添加 `start_time: Instant`
   - 添加 `complete()` 方法计算耗时
   - 修改 `render()` 显示耗时

2. 测试:
   ```bash
   cargo test -p rusty-claude-cli -- canvas::tool_trace
   ```

### Step 2: 成本图表（预计3小时）

1. 新建 `canvas/cost_chart.rs`:
   - 实现 `CostChartPanel` 结构体
   - 实现ASCII图表渲染
   - 添加颜色编码（绿/黄/红）

2. 集成到 `canvas/mod.rs`:
   - 添加模块声明
   - 在 `Canvas` 中添加字段
   - 添加 `update_cost_chart()` 方法

3. 测试:
   ```bash
   cargo test -p rusty-claude-cli -- canvas::cost_chart
   ```

### Step 3: 会话对比（预计2小时）

1. 新建 `canvas/session_diff.rs`:
   - 实现 `SessionSummary` 和 `SessionDiffPanel`
   - 实现对比渲染逻辑
   - 添加高亮差异功能

2. 集成到 `canvas/mod.rs`:
   - 添加模块声明和导出
   - 添加 `save_session()` 方法

3. 测试:
   ```bash
   cargo test -p rusty-claude-cli -- canvas::session_diff
   ```

---

## 四、文件清单

### 新增文件
```
rust/crates/rusty-claude-cli/src/canvas/
├── cost_chart.rs        # 成本图表面板
└── session_diff.rs      # 会话对比面板
```

### 修改文件
```
rust/crates/rusty-claude-cli/src/
├── canvas/
│   ├── mod.rs           # 集成新模块
│   └── tool_trace.rs    # 添加工具耗时
```

### 新增文档
```
docs/
├── phase5-plan.md       # 本方案
├── phase5-implementation-report.md  # 实施报告
└── phase5-verification-report.md    # 验证报告
```

---

## 五、验证标准

### 编译验证
```bash
cargo build -p rusty-claude-cli
# 应成功编译，无新错误
```

### 单元测试
```bash
cargo test -p rusty-claude-cli -- canvas
# 所有测试应通过
```

### 手动验证
```bash
# 启动应用
cargo run -p rusty-claude-cli -- --layout full-workspace

# 观察:
# 1. ToolTracePanel 显示每次调用的耗时
# 2. 新增 CostChartPanel 显示成本趋势
# 3. 新增 SessionDiffPanel 显示会话对比
```

---

## 六、创新亮点

1. **纯Rust实现** - 无外部依赖，使用标准库
2. **跨平台兼容** - Windows/Linux/macOS 均可运行
3. **ASCII艺术** - 无需图形库，终端友好
4. **模块化设计** - 每个功能独立模块，易于维护

---

## 七、求职价值

### 展示的技能
1. **系统设计能力** - 从需求到实现的完整流程
2. **Rust编程能力** - 所有权、生命周期、异步编程
3. **UI/UX设计** - 终端界面设计，用户体验优化
4. **测试驱动** - 完整的单元测试覆盖

### 技术关键词
- Rust, crossterm, terminal UI
- ASCII art rendering
- Modular architecture
- Unit testing

---

## 八、时间估算

| 任务 | 预计时间 |
|------|----------|
| 工具耗时显示 | 2小时 |
| 成本图表 | 3小时 |
| 会话对比 | 2小时 |
| 测试与文档 | 2小时 |
| **总计** | **9小时** |

---

**状态**: 待实现  
**优先级**: 高  
**风险**: 低（纯UI变更，不影响核心功能）
