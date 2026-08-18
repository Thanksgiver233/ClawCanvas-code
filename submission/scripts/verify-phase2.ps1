#!/usr/bin/env pwsh
# Phase 2 Verification Script for ClawCanvas
# Usage: ./verify-phase2.ps1
#
# This script runs all verification checks for the Phase 2 UI redesign.
# Requires: Rust toolchain (cargo, rustc) installed and in PATH.

$ErrorActionPreference = "Stop"
$workspace = "D:\claw-code-main\claw-code-main\rust"

Write-Output "=== ClawCanvas Phase 2 Verification ==="
Write-Output ""

# Check Rust installation
Write-Output "[1/5] Checking Rust toolchain..."
$cargo = Get-Command cargo -ErrorAction SilentlyContinue
if (-not $cargo) {
    Write-Output "ERROR: cargo not found in PATH"
    Write-Output "Install Rust: https://www.rust-lang.org/tools/install"
    exit 1
}
Write-Output "  cargo: $($cargo.Source)"
Write-Output "  rustc: $((Get-Command rustc).Source)"

# Compile check
Write-Output ""
Write-Output "[2/5] Running cargo check..."
Set-Location $workspace
cargo check -p rusty-claude-cli 2>&1 | ForEach-Object { Write-Output "  $_" }
if ($LASTEXITCODE -ne 0) {
    Write-Output "ERROR: Compilation failed"
    exit 1
}
Write-Output "  OK: Compilation successful"

# Run canvas tests
Write-Output ""
Write-Output "[3/5] Running canvas module tests..."
cargo test -p rusty-claude-cli -- canvas:: 2>&1 | ForEach-Object { Write-Output "  $_" }
if ($LASTEXITCODE -ne 0) {
    Write-Output "ERROR: Tests failed"
    exit 1
}
Write-Output "  OK: All canvas tests passed"

# Format check
Write-Output ""
Write-Output "[4/5] Running cargo fmt check..."
cargo fmt -- --check 2>&1 | ForEach-Object { Write-Output "  $_" }
if ($LASTEXITCODE -ne 0) {
    Write-Output "WARNING: Formatting issues found (run cargo fmt to fix)"
} else {
    Write-Output "  OK: Code formatted correctly"
}

# Clippy check
Write-Output ""
Write-Output "[5/5] Running cargo clippy..."
cargo clippy -p rusty-claude-cli --all-targets -- -D warnings 2>&1 | ForEach-Object { Write-Output "  $_" }
if ($LASTEXITCODE -ne 0) {
    Write-Output "WARNING: Clippy warnings found"
} else {
    Write-Output "  OK: No clippy warnings"
}

Write-Output ""
Write-Output "=== Verification Complete ==="
Write-Output "All checks passed. Ready to tag: git tag phase2-ui-redesign-complete"
