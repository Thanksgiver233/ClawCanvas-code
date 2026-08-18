# BUILD GUIDE / 构建指南

This guide documents the build process and release artifacts for ClawCanvas.  
本文档记录了 ClawCanvas 的构建流程和发布产物。

---

## Build Commands / 构建命令

### Development Build / 开发构建

```bash
cd rust
cargo build -p rusty-claude-cli
```

### Release Build / 发布构建

```bash
cd rust
cargo build -p rusty-claude-cli --release
```

### Run Tests / 运行测试

```bash
# All tests / 所有测试
cargo test -p rusty-claude-cli

# Canvas module tests / Canvas 模块测试
cargo test -p rusty-claude-cli -- canvas

# File watcher tests / 文件监听测试
cargo test -p rusty-claude-cli -- file_watcher
```

### Code Formatting / 代码格式化

```bash
cargo fmt --all -- --check
```

### Clippy Lints / Clippy 检查

```bash
cargo clippy -p rusty-claude-cli -- -D warnings
```

---

## Output Artifacts / 输出产物

### Binary Location / 二进制文件位置

| Type / 类型 | Location / 位置 | Size / 大小 |
|-------------|-----------------|-------------|
| Debug / 调试 | `rust/target/debug/claw.exe` | ~1.6 MB |
| Release / 发布 | `rust/target/release/claw.exe` | ~0.8 MB |

### Verification / 验证

```powershell
# Check if binary exists / 检查二进制文件是否存在
Test-Path D:\claw-code-main\claw-code-main\rust\target\debug\claw.exe

# Check binary size / 检查二进制大小
Get-Item rust\target\debug\claw.exe | Select-Object Length
```

---

## Release Checklist / 发布清单

- [ ] All tests passing / 所有测试通过: `cargo test`
- [ ] No clippy warnings / 无 Clippy 警告: `cargo clippy -- -D warnings`
- [ ] Code formatted / 代码已格式化: `cargo fmt -- --check`
- [ ] README updated / README 已更新
- [ ] CHANGELOG updated / 变更日志已更新
- [ ] Version bumped in Cargo.toml / Cargo.toml 版本号已更新
- [ ] Git tag created / Git 标签已创建: `git tag v1.0.0`
- [ ] GitHub release published / GitHub 发布已创建

---

## Publishing to crates.io (Optional) / 发布到 crates.io（可选）

```bash
cd rust/crates/rusty-claude-cli
cargo package --list  # Verify package contents / 验证包内容
cargo publish         # Requires crates.io account / 需要 crates.io 账户
```

---

## CI/CD Pipeline (Future) / CI/CD 流水线（未来）

Recommended GitHub Actions workflow / 推荐的 GitHub Actions 工作流：

```yaml
name: Build and Test / 构建和测试
on: [push, pull_request]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: dtolnay/rust-toolchain@stable
      - run: cd rust && cargo build --all
      - run: cd rust && cargo test --all
      - run: cd rust && cargo clippy --all -- -D warnings
```

---

## Manual Testing / 手动测试

### Test Layout Modes / 测试布局模式

```bash
# Chat-only mode (default) / 单列模式（默认）
cargo run --bin claw

# Dual-pane mode / 双栏模式
cargo run --bin claw -- --layout dual-pane

# Full-workspace mode / 三栏模式
cargo run --bin claw -- --layout full-workspace
```

### Test Small Terminal Fallback / 测试小终端回退

```bash
# Simulate small terminal / 模拟小终端
TERM=dumb COLUMNS=40 LINES=10 cargo run --bin claw
# Should fallback to single column mode / 应回退到单列模式
```

### Test JSON Output / 测试 JSON 输出

```bash
# JSON mode disables canvas / JSON 模式禁用 Canvas
cargo run --bin claw -- --output-format json
```

---

## Troubleshooting / 故障排除

### Build Fails on Windows / Windows 构建失败

```powershell
# Clean and rebuild / 清理并重新构建
Remove-Item -Recurse -Force rust/target
cd rust
cargo build -p rusty-claude-cli
```

### Missing Dependencies / 缺少依赖

```bash
# Update Rust toolchain / 更新 Rust 工具链
rustup update stable
rustup component add rustfmt clippy
```

### Terminal Display Issues / 终端显示问题

- Ensure 256-color support in terminal / 确保终端支持 256 色
- Use Windows Terminal, iTerm2, or modern terminals / 使用 Windows Terminal、iTerm2 或现代终端
- Avoid PuTTY or old cmd.exe / 避免使用 PuTTY 或旧版 cmd.exe

---

## Version History / 版本历史

| Version / 版本 | Date / 日期 | Notes / 说明 |
|----------------|-------------|--------------|
| 1.0.0 | 2026-08-18 | Initial release with Phase 1-5 features / 初始发布，包含 Phase 1-5 功能 |

---

**Last Updated / 最后更新:** 2026-08-18  
**Author / 作者:** Thanksgiver
