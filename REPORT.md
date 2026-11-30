# Assignment 1: `for` and `do/while` Loops by Desugaring

**Course:** Formal Languages & Compilers — University of Trento  
**Group Deliverable:**
- Daulet Tlegenov
- Othman Ouledbyi

---

## 1. Our Approach

The goal of this assignment is to extend the Eta programming language with surface syntax for `for` and `do/while` loops. Rather than extending downstream compiler phases—such as the variable resolver, typechecker, WTAC intermediate representation generator, optimizer, or WebAssembly code emitter—we implemented both loop forms entirely within the front-end parser via **syntactic desugaring**. 

During parsing, `for` and `do/while` constructs are parsed and directly lowered into existing core statements: `StatementKind::Compound` blocks and `StatementKind::While` loops. This design guarantees zero downstream architectural changes, preserves language invariants, and enables all existing optimization passes to apply immediately.

---

## 2. What We Changed

Our modifications are localized to two front-end compiler files in `rwetac`:

### 2.1 Lexical Tokens (`rwetac/src/token.rs`)
- Added two keyword variants to `Token`:
  ```rust
  #[token("for")]
  For,
  #[token("do")]
  Do,
  ```
- Updated skipped whitespace to include carriage return `\r` (`#[logos(skip r"[ \t\f\r]+")]`) for cross-platform compatibility across UNIX and Windows environments.

### 2.2 Parser & Desugaring Transformations (`rwetac/src/parser.rs`)
- **Statement Dispatch:** Updated `parse_statement()` to dispatch `Token::For` to `self.parse_for()` and `Token::Do` to `self.parse_do_while()`.
- **Automatic Semicolon Insertion (ASI):** In Eta, closing braces `}` ordinarily trigger synthetic semicolons unless followed by `else`. We adjusted this check so that `while` can immediately follow the closing brace of a `do { ... }` block on the same line without tripping an unexpected semicolon error. We also accept optional semicolons between statements.

#### `for` Loop Desugaring (`parse_for` and `parse_for_update`)
Syntax supported: `for [init]; [cond]; [update] { body }` (with or without parentheses).
- **Initializer (`init`):** Supports variable declarations (`i: int = 0`), assignments (`i = 0`), procedure calls, or empty statements.
- **Condition (`cond`):** Parses a boolean expression; if omitted, defaults to literal `true`.
- **Update (`update`):** Parses single or multiple assignments (`i, j = i + 1, j - 1`) or procedure calls without requiring a trailing semicolon.
- **Transformation:**
  ```text
  {
      init;
      while (cond) {
          { body }
          update;
      }
  }
  ```
  Wrapping the construct in an outer `Compound` block ensures that any induction variable declared in `init` is restricted to the loop's lexical scope and cleanly dropped upon loop termination.

#### `do/while` Loop Desugaring (`parse_do_while`)
Syntax supported: `do { body } while (cond)` (with optional trailing semicolon).
- To preserve post-condition semantics (executing `body` at least once before testing `cond`) without duplicating the AST of `body`, we desugar using a synthetic boolean entry flag:
  ```text
  {
      $do_flag_N: bool = true;
      while ($do_flag_N) {
          body;
          $do_flag_N = cond;
      }
  }
  ```
- **Identifier Hygiene:** The parser generates unique identifiers prefixed with `$` (e.g. `$do_flag_0`, `$do_flag_1`). Because `$` is syntactically illegal in user Eta identifiers (`[_a-zA-Z][_0-9a-zA-Z]*`), the compiler-generated variable can never collide with, shadow, or be captured by user variables.

---

## 3. Testing & Verification

We authored six example programs in `examples/` that all demonstrate both `for` and `do/while` loops:
1. `01_for_sum.eta`: Computes arithmetic progression using `for` and verifies triangular summation using `do/while`.
2. `02_do_while_gcd.eta`: Computes GCD via `do/while` Euclidean algorithm across multiple pairs generated in a `for` loop.
3. `03_for_array_reverse.eta`: In-place heap array reversal with `for` loops, verified with a `do/while` checksum loop.
4. `04_do_while_collatz.eta`: Computes the Collatz stopping time with `do/while`, evaluated over an input range using `for`.
5. `05_nested_for_do_while.eta`: Outer `for` loop over numeric ranges with inner `do/while` digit extraction.
6. `06_scope_and_edge_cases.eta`: Tests induction variable shadowing in `for`, zero-iteration / false-condition in `do/while`, and identifier hygiene.

The automated test runner `./run_examples.sh` compiles all 6 programs, executes the emitted WebAssembly via the Wasmer runtime, and verifies all expected exit codes. In addition, the complete compiler test suite (`cargo test --workspace`, 81 integration tests + unit tests) passes without error.

---

## 4. Lessons Learned

1. **Power of Front-End Desugaring:** Expressing higher-level control flow in terms of simpler primitives drastically reduces compiler surface area while preserving end-to-end functionality across optimization and emission.
2. **Grammar and Lexer ASI Interactions:** Context-sensitive token interactions (such as ASI after `}`) require careful cooperation between the lexer and parser.
3. **Compiler Identifier Hygiene:** Synthetic temporary variables introduced by transformations must never leak into the source language's lexical namespace. Exploiting non-identifier character prefixes (`$`) guarantees hygiene by construction.
