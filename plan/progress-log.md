# Progress Log

Filled in by Claude after each daily check-in. Scoring and rules: see "Daily check-in with me" in `daily-plan.md`.

This file is the summary. The full test for each day (every question, your answer, score and feedback) is in `check-ins/day-NN.md`.

## Revision list (topics scored 3 or below, clear when re-tested at 4+)

| Topic | From day | Score | Revise by | Re-test score |
|---|---|---|---|---|
| ~~Data types: 7 primitives, `typeof` quirks, `Array.isArray`~~ | 1 | 2 | Day 2 | **5 - cleared (Day 2)** |
| var/let/const: why `var` causes bugs; `let i` before a loop | 1 | 3 | Day 3 | 3 (Day 2) - still open |
| ~~Return vs print: reusability, testability~~ | 1 | 3 | Before Day 3 | 1 (Day 2), **4 - cleared (Day 2 re-test)** |
| ~~switch fall-through and `break`~~ | 2 | 1 | Before Day 3 | **5 - cleared (Day 2 re-test)** |
| ~~Arrow functions and default parameters~~ | 2 | 2 | Before Day 3 | **5 - cleared (Day 2 re-test)** |
| Tracing control flow (`continue`) | 2 | 3 | Day 4 | |
| if/else vs switch: ranges, combined conditions | 2 | 3 | Day 4 | |
| Off-by-one: loop bounds | 2 | 3 | Day 4 | |
| `for...in` keys are strings | 2 | 4 | - (note only) | |
| ~~`forEach` returns `undefined` and doesn't change the array; `map` for new arrays~~ | 3 | 2 | Day 4 check-in | **4 - cleared (Day 4)** |
| ~~`splice(start, deleteCount)`: tracing return value and the mutated array~~ | 3 | 3 | Day 5 | **4 - cleared (Day 4)** |
| Destructuring rename `{ city: town }` creates a variable, object unchanged | 3 | 3 | Day 5 | |
| ~~Private fields: `SyntaxError` before anything runs~~ | 4 | 2 | Day 5 check-in | 3 (Day 5), **5 - cleared (Day 6)** |
| ~~`static`: lives on the class; no `this` needed~~ | 4 | 3 | Day 5 check-in | **4 - cleared (Day 5)** |
| Strict mode is decided by where the code is written | 4 | 3 | Day 7 | Not verified (Day 5) |
| Write `once` from memory | 5 | 3 | Day 7 | |

## Daily scores

| Day | Date | Topics tested | Scores | Average | Decision | Notes |
|---|---|---|---|---|---|---|
| 1 | 2026-11-08 | var/let/const, const reassign, const mutation, data types, operators, template strings, return vs print, swap | 3, 5, 4, 2, 4, 5, 3, 5 | 3.9 | Move on; redo data types first | Strong on errors and coercion; answers often incomplete until prompted |
| 2 | 2026-11-18 | for...of/in, for vs while, switch, arrow + default params, control flow order, return vs print, data types, var, switch vs if, off-by-one | 4, 4, 1, 2, 3, 1, 5, 3, 3, 3 | 2.9 | **Not ready for Day 3.** Finish functions lesson, study switch, make Day 2 functions return; 5-question re-test | Data types fixed (2 -> 5). Day 2 lesson items skipped; return vs print still not applied |
| 2 (re-test) | 2026-11-19 | switch fall-through, default params, arrow body, return vs print, arrow + switch + return | 5, 5, 5, 4, 5 | 4.8 | **Move on to Day 3** | All three weak topics cleared. Notes and first commit still pending |
| 3 | 2026-12-09 | map/filter/forEach, reduce, slice vs splice, sort, Object vs Map, Set, destructuring, spread, write reduce, chaining | 2, 5, 3, 4, 5, 4, 3, 5, 4, 4 | 3.9 | Move on to Day 4 after the Day 3 redo block; re-test `forEach` | Strong on reduce, Map, shallow copy. Skipped the "explain" half of Q9/Q10. Day 3 programs print instead of return again |
| 4 | 2026-12-20 | new/prototype, getters, strict mode, static, private fields, inheritance, polymorphism, composition, prototypes, modules, forEach, splice | 5, 4, 3, 3, 2, 4, 4, 4, 5, 4, 4, 4 | 3.8 | Move on after the code fixes; re-test private fields, static, strict mode | `forEach` and `splice` cleared. Often skipped the "why" |
| 5 | 2026-12-21 | scope, hoisting, loop trap, closures, this, call/bind, memoize, private fields, static, `this` in callbacks, once | 4, 5, 5, 5, 4, 4, 5, 3, 4, 4, 3 | 4.2 | Move on to Day 6; re-test `SyntaxError` timing and strict mode | Strict mode not scored (pasted answer). `static` cleared |
| 6 | 2026-12-29 | promises, event loop, allSettled, error timing, narrowing, generics, abstract class, utility types, unknown vs any, classes | 4, 4, 4, 5, 5, 5, 5, 5, 5, 5 | 4.7 | **Move on to Day 7** | Best so far. `SyntaxError` timing cleared. Rejects with plain text instead of `new Error`. Fixes open in 22, 34, 35 |
