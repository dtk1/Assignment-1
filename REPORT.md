# Assignment 1: `for` and `do/while` Loops by Desugaring

**Course:** Formal Languages & Compilers — University of Trento  
**Task:** Add surface syntax for `for` and `do/while` loops to the Eta compiler via desugaring.

---

## 1. Files Changed and Implementation Details

We extended the front-end compiler pipeline in two files: `rwetac/src/token.rs` and `rwetac/src/parser.rs`. No downstream compiler components (variable resolver, typechecker, WTAC IR generator, optimizer, or WebAssembly emitter) required modification.

### 1.1 Lexer Tokens (`rwetac/src/token.rs`)
- Added two keyword tokens to the `Token` enum with Logos attributes:
  ```rust
  #[token("for")]
  For,
  #[token("do")]
  Do,
  ```

### 1.2 Parser & Desugaring (`rwetac/src/parser.rs`)
- **Parser State:** Added `loop_counter: usize` to `Parser` to generate distinct identifiers for synthetic loop variables across nested loops.
- **Statement Dispatch:** Updated `parse_statement()` to dispatch `Token::For` to `self.parse_for()` and `Token::Do` to `self.parse_do_while()`.
- **Automatic Semicolon Insertion (ASI) Adjustment:**
  In `parse_statement()` for `Token::LBrace`, the parser previously required a semicolon after `}` unless followed by `else`. We updated this condition to `if *self.peek() != Token::Else && *self.peek() != Token::While` so that `do { ... } while (cond)` does not fail when `}` and `while` appear on the same line.

### 1.3 Desugaring Transformations

#### `for` Loop Desugaring (`parse_for` and `parse_for_update`)
Syntax supported: `for [init]; [cond]; [update] { body }` (with or without parentheses).
- **Initializer (`init`):** Parses a variable declaration, assignment, procedure call, or empty statement.
- **Condition (`cond`):** Parses a boolean expression; if omitted, defaults to literal `true`.
- **Update (`update`):** Parses an assignment (single or multi-variable) or procedure call without requiring a trailing semicolon.
- **Desugared AST Structure:**
  ```text
  {
      init;
      while (cond) {
          { body }
          update;
      }
  }
  ```
  Wrapping the desugared construct in an outer `Compound` block ensures that any induction variable declared in `init` (e.g., `i: int = 0`) enters a fresh lexical scope and is automatically dropped upon loop exit, preventing scope leakage.

#### `do/while` Loop Desugaring (`parse_do_while`)
Syntax supported: `do { body } while (cond)`
- To preserve strict post-condition semantics (executing `body` at least once before testing `cond`) without duplicating the AST of `body`, we desugar using a unique boolean entry flag:
  ```text
  {
      _do_flag_N: bool = true;
      while (_do_flag_N) {
          body;
          _do_flag_N = cond;
      }
  }
  ```
  `cond` is evaluated strictly at the end of every iteration after `body` executes.

---

## 2. Design Decisions & Rationale

1. **Desugaring in the Parser vs. AST Expansion:**
   Eta already employs desugaring in the parser for features like string literals (desugared to array literals). Desugaring `for` and `do/while` directly into `StatementKind::Compound` and `StatementKind::While` keeps the AST compact and guarantees zero changes to the typechecker, CFG construction, reaching definitions, liveness analysis, and WASM code emission.
2. **Boolean Flag vs. Short-Circuit Evaluation for `do/while`:**
   In Eta, binary logical operators (`&`, `|`) are lowered eagerly in the intermediate representation rather than short-circuiting. Desugaring `do/while` to `while (flag | cond)` would evaluate `cond` on the first iteration before `body` has executed (which can lead to undefined behavior or division by zero if `cond` depends on variables initialized inside `body`). Updating `_do_flag = cond` at the latch guarantees strict post-condition semantics with zero code duplication.

---

## 3. Lessons Learned

1. **Interactions with Automatic Semicolon Insertion (ASI):**
   Grammar extensions interact subtly with ASI. In Eta, newlines after `}` trigger synthetic semicolons, whereas single-line constructs (`} while (...)`) do not. The parser must anticipate both cases by tolerating optional semicolons between `}` and `while`.
2. **Compiler Temporary Naming Collisions:**
   The backend IR generator (`wtac_gen`) generates intermediate variables using the prefix `tmp.N`. If a user declares a local variable named `tmp`, the resolver renames it to `tmp.N`, leading to duplicate identifier collisions in the flat WebAssembly local namespace. Compiler temporaries should always use dedicated non-user identifier prefixes (e.g. `__tmp`).
3. **Power of Lexical Scoping via Compound Blocks:**
   By wrapping `for` in a `Compound` block, the existing resolver's `StackMap` seamlessly handles variable scoping, shadowing, and cleanup without a single line of resolver code.
