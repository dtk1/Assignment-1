# Assignment 1 – For and Do/While Loops

## Our approach

The goal of this assignment was to add `for` and `do/while` loops to Eta, but its only supported `while` loops. So to handle both loops in the parser by converting them into statements that the compiler already supports. This ia desugaring, and it allowed us to keep the rest of the compiler unchanged.

## What we changed

Most of our changes were made in two files: `rwetac/src/token.rs` and `rwetac/src/parser.rs`. In `token.rs`, we added `for` and `do` as keywords. In `parser.rs`, we updated `parse_statement` and added `parse_for`, `parse_for_update` and `parse_do_while` to handle the new syntax. We also adjusted the handling of semicolons so that `while` can follow the closing brace of the `do` block.

For the `for` loop, we put the initialization before a regular `while` loop and the update at the end of its body. The condition is checked before every iteration. So we wrapped everything in an extra block so that variables declared in the initialization stay within the loop's scope. The original loop body keeps its own scope as well. We also allowed optional clauses and treated a missing condition as `true`.

For the `do/while` loop, we used a temporary Boolean variable initialized to `true`. This makes the body run at least once. At the end of each iteration, the variable is updated with the result of the loop condition. Then parser generates a unique name such as `$do_flag_0` for the variable. Since `$` is not allowed in normal Eta identifiers, it does not conflict with a variable declared by the user. This way also avoids duplicating the loop body.

## Testing

We included six example programs covering summation, GCD, array reversal, the Collatz sequence, nested loops and variable scoping. The last example also checks what happens when a `do/while` condition is initially false. The `run_examples.sh` script compiles and runs each program and compares its result with the expected value.

## What we learned

The main lesson from this assignment is that adding new syntax does not always require changing the entire compiler. By using desugaring, we were able to reuse the existing type checker and code generator. We also learned why the order of statements and variable scope matter when translating one loop into another, and why generated variables need to have names that cannot conflict with user-defined ones.
