# Day 05 Check-in - 2026-12-21

**Day's topics:** scope and the scope chain, hoisting and the TDZ, closures (`var` loop trap, what a closure captures, `memoize`, `once`), `this`, `call` / `apply` / `bind`; retests from Day 4: private fields, `static`, strict mode
**Phani's report:** Programs 19 (counter), 20 (once) and 21 (memoize) written. Notes files skipped by choice. Day 4 redo fixes partly done.

## Questions and answers

| # | Topic | Question | Answer (summary) | Score | Feedback |
|---|---|---|---|---|---|
| 1 | Scope | Nested function reading `x`, `y`, `a`; `var a` / `let b` inside an `if` | `global outer 1`, then `ReferenceError` for `b`; lexical scope | 4 | Didn't say what `var` does: it is function-scoped, so `a` lives in `outer`'s scope; `let` is block-scoped |
| 2 | Hoisting | `var`, `let`, function declaration, `const` arrow - each called above its line | `undefined`, `ReferenceError`, `Hi`, `ReferenceError`; explained the setup phase | 5 | Name it: temporal dead zone (TDZ) |
| 3 | Closure loop trap | `var i` vs `let j` with `setTimeout`; fix without `let` | `3 3 3`, `0 1 2`; one `i` vs three `j` bindings; IIFE fix | 5 | Callbacks run after the loop because `setTimeout` waits for the current code to finish (event loop, Day 6) |
| 4 | What a closure captures | `name` changed before return; why it still exists; definition | `Hi Sita`; closure keeps the outer environment; good definition | 5 | Say it: a closure captures the variable, not a copy of its value |
| 5 | `this` | `user.regular()`, detached `f()`, arrow in an object literal | `Ravi`, `TypeError`, `undefined` | 4 | Missed that line 2 throws, so line 3 never runs. An object literal's `{ }` is not a scope |
| 6 | `call` / `bind` | Detached `acc.deposit`; fix 3 ways; `call` vs `bind` | `TypeError` ("most likely"); `bind`, `call`, arrow fixes all correct; good `call` vs `bind` | 4 | Be definite. Class code is always strict, so `this` is `undefined` even in a CommonJS file |
| 7 | `memoize` | Where the cache lives; two memoized functions; multi-argument key | Closure scope; separate caches; key from all args with `JSON.stringify` | 5 | `arguments` doesn't exist in arrow functions - use `...args`. `JSON.stringify` keys have limits |
| 8 | Private fields (Day 4 retest) | `console.log("start")` then `w.#amount` outside the class | `start`, `0`, then `SyntaxError`. `_` vs `#` explained well | 3 | Timing wrong again: a `SyntaxError` is found at parse time, so nothing prints, not even `start`. `_` vs `#` fixed (was 2) |
| 9 | `static` (Day 4 retest) | Why `fromFahrenheit` is static; calling it on an instance | Needs no `this`; `TypeError`; call it on the class | 4 | Up from 3. The lookup path is instance -> `Temperature.prototype` -> `Object.prototype`; the class itself is never on it |
| 10 | Strict mode (Day 4 retest) | Getter-only assignment in `.cjs` vs `.mjs`; follow-up with the assignment inside a method | Correct, but both answers pasted as pre-formatted lists after being asked not to paste | - | Not scored. Stays at 3 (last verified) |
| 11 | `this` in callbacks | `map` with a `function` callback vs an arrow inside a class | `TypeError`; `["Ravi @ Divami", "Sita @ Divami"]`; fix with `map`'s `thisArg` | 4 | Say who calls it: `map` calls the callback as a plain function. Also `.bind(this)` and `const self = this` |
| 12 | `once` | Write `once(fn)`; what it closes over; why store the result | `fn`, `called`, `result`; result returned without running again | 3 | Code skipped - it was the main ask |

## Topic scores

| Topic | Score | Status |
|---|---|---|
| Scope (`var` function scope vs `let` block scope) | 4 | Move on |
| Hoisting, TDZ | 5 | Move on |
| Closure loop trap | 5 | Move on |
| What a closure captures | 5 | Move on |
| `this` rules | 4 | Move on |
| `call` / `apply` / `bind` | 4 | Move on |
| `memoize` | 5 | Move on |
| Private fields - parse-time `SyntaxError` | 3 | Redo before the Day 6 check-in (second miss) |
| `static` | 4 | Move on |
| Strict mode (where code is written) | 3 | Revise within 2 days - not verified today |
| `this` in callbacks | 4 | Move on |
| Writing `once` | 3 | Revise within 2 days |

**Average:** 4.2 / 5 (11 scored questions; Q10 not scored)
**Decision:** Move on to Day 6. Re-test the `SyntaxError` timing and strict mode in the Day 6 check-in, typed or spoken, not pasted.

## What went well

- Best check-in so far (Day 3: 3.9, Day 4: 3.8). Hoisting, the loop trap, closures and `memoize` were complete, with mechanisms, not just outputs.
- `static` improved from 3 to 4; `_` vs `#` now explained clearly.
- Knew `map`'s `thisArg` and the IIFE fix - details most people miss.

## What to fix

- **Errors and timing:** a `SyntaxError` stops the whole file before it runs; an uncaught runtime error stops everything after its line. Missed in Q5 and Q8.
- **Answer every part.** Q12 skipped the code; Q5 skipped what happens after the throw.
- **Be definite.** "Most likely", "I think so", "maybe this would be helpful" - each time the answer was right.
- **No pasting in check-ins.** Q10 couldn't be scored.
- Day 4 redo still open: round `Circle` at print time, keep `area()` returning a number, the line-42 crash in 18, the stray `acc.withdraw` line, `withdraw(0)`, the `Error: ` prefix, and the missing `instanceof` print in 16.

## Added to revision list

- `SyntaxError` = parse time, nothing runs (3, second miss)
- Strict mode is decided by where the code is written (3, not verified)
- Write `once` from memory (3)
