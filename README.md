# Assignment 1: `for` and `do/while` Loops by Desugaring

**Course:** Formal Languages & Compilers — University of Trento  
**Deliverables satisfied:**
1. **6 example source programs** that demonstrate `for` and `do/while` (`examples/01_for_sum.eta` through `examples/06_scope_and_edge_cases.eta`)
2. **Local, runnable project** with modified compiler and runtime (`rwetac/` and `runtime/`)
3. **1-page description and lessons learned** (`REPORT.md`)
4. **Assignment specification** (`A1.md`)

---

## Quick Start

### Prerequisites
- Rust 1.85+ (Edition 2024 support via `rustup`)

### 1. Build Compiler and Runtime
```bash
cargo build --workspace
```

### 2. Run All 6 Assignment 1 Examples
```bash
./run_examples.sh
```
This script compiles each example program from `.eta` to `.wat` using `rwetac`, executes the `.wat` WebAssembly using `runtime`, and verifies the returned result against the expected value.

### 3. Run Test Suite
```bash
cargo test --workspace
```
This runs all parser unit tests, typechecker tests, and runtime integration tests (including dedicated integration tests for `for` and `do/while`).

---

## Project Structure

```text
.
├── A1.md                 # Assignment 1 specification prompt
├── Cargo.toml            # Minimal workspace manifest (rwetac + runtime)
├── REPORT.md             # 1-page report detailing design decisions and lessons learned
├── README.md             # This instruction manual
├── run_examples.sh       # Script to compile, run, and verify all 6 examples
├── rust-toolchain.toml   # Rust toolchain configuration
├── examples/             # Deliverable 1: 6 example Eta programs
│   ├── 01_for_sum.eta
│   ├── 02_do_while_gcd.eta
│   ├── 03_for_array_reverse.eta
│   ├── 04_do_while_collatz.eta
│   ├── 05_nested_for_do_while.eta
│   └── 06_scope_and_edge_cases.eta
├── rwetac/               # Modified Eta compiler
│   └── src/
│       ├── token.rs      # Lexer: added `Token::For` and `Token::Do`
│       └── parser.rs     # Parser: `parse_for` and `parse_do_while` desugaring
└── runtime/              # WebAssembly execution harness and integration tests
```

---

## Example Programs Overview

| File | Title | Features Demonstrated | Expected Output |
|---|---|---|---|
| `01_for_sum.eta` | Arithmetic Series Sum | Induction variable declaration, condition, update step, sum accumulation | `55` |
| `02_do_while_gcd.eta` | Euclidean Algorithm GCD | Post-condition loop, multiple assignments, runs body before check | `21` |
| `03_for_array_reverse.eta` | Array Allocation & Reversal | Heap array population and in-place reversal using `for` | `361` |
| `04_do_while_collatz.eta` | Collatz Sequence Steps | `do/while` loop with nested `if/else` control flow | `16` |
| `05_nested_for_do_while.eta` | Nested Loops Digit Sum | Outer `for` loop combined with inner `do/while` loop | `57` |
| `06_scope_and_edge_cases.eta` | Scoping & Edge Cases | Variable shadowing, lexical scope exit, `do/while` initial-false condition | `116` |
