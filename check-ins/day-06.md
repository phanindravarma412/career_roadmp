# Day 06 Check-in - 2026-12-29

**Day's topics:** promises, `async`/`await`, event loop, `Promise.allSettled`; TypeScript: interfaces, unions, narrowing, `unknown` vs `any`, generics, utility types, abstract classes, `#` vs `private`; retest from Days 4-5: `SyntaxError` timing
**Phani's report:** Day 6 programs 22-35 written. Asked for a check-in weighted to programming (7 programming, 3 theory). Restarted once after question 1; the first attempt is not scored.

## Questions and answers

| # | Topic | Question | Answer (summary) | Score | Feedback |
|---|---|---|---|---|---|
| - | Promises (before the restart) | Write `getUser(id)` that fails for an invalid id | Used `throw` inside the `setTimeout` callback | - | Not scored. Nobody catches that `throw`, so the program crashes. Use `reject` |
| 1 | Promises, `try/catch/finally` | Write `placeOrder(quantity)` and handle failure | Correct limits, `reject`, `finally` | 4 | Rejected with plain text; use `new Error(...)` so `error.message` works |
| 2 | Event loop | Order of `A`-`E` with `setTimeout` and chained `.then` | `A E C D B`; "delay functions go to another queue" | 4 | Order right. Didn't name the macrotask queue or say that microtasks run first |
| 3 | `Promise.allSettled` | Run 3 calls together, one fails; total time | `allSettled`, both statuses handled, 3 seconds | 4 | With a real `Error`, `result.reason` prints `Error: Server down`; use `.reason.message` |
| 4 | Error timing (Day 4-5 retest) | `user.sayHello()` vs `w.#money = 1000` outside the class | `Start` then `TypeError`; `SyntaxError` and nothing prints; explained why | 5 | Up from 3. The answer to an earlier version was shown first, then a new version was asked |
| 5 | Unions, narrowing with `in` | `describePayment` for card or UPI | Correct interfaces, union and `in` check | 5 | Needed the full code for this during the lesson. Add the `: string` return type |
| 6 | Generics | `ApiResponse<T>` and `makeResponse`; what `any` breaks | Correct; no compile error, so it fails at run time | 5 | - |
| 7 | `abstract class` | Throwing base method vs `abstract`; abstract class vs interface | Run time vs compile time; shared code | 5 | - |
| 8 | Utility types | `NewProduct`, `ProductCard`, `updateProduct`; is the original changed? | `Omit`, `Pick`, `Partial<Omit<...>>`; original stays 15 | 5 | Needed the full code for this during the lesson |
| 9 | `unknown` vs `any` | `JSON.parse` returning a wrong type; make it safe | `any` hides it; `TypeError`; full `unknown` check with `null` | 5 | - |
| 10 | Classes | Write `Wallet implements Payable` with a private balance; why `#` | Correct checks and order, getter only, `readonly`; `#` is private at run time | 5 | Handled zero correctly, which `BankAccount` had missed |

## Topic scores

| Topic | Score | Status |
|---|---|---|
| Promises, `async`/`await` | 4 | Move on |
| Event loop | 4 | Move on - learn the queue names |
| `Promise.allSettled` | 4 | Move on |
| `SyntaxError` vs `TypeError` timing | 5 | Move on - cleared |
| Unions and narrowing | 5 | Move on |
| Generics | 5 | Move on |
| `abstract class` vs interface | 5 | Move on |
| Utility types | 5 | Move on |
| `unknown` vs `any` | 5 | Move on |
| Classes, `#` vs `private` | 5 | Move on |

**Average:** 4.7 / 5 (10 scored questions)
**Decision:** Move on to Day 7.

## What went well

- Best check-in so far (Day 5: 4.2).
- `SyntaxError` timing cleared after two misses, with the right reason.
- Answered every part from Q3 on. Skipping the "why" was a repeated habit on Days 1-5.
- Narrowing and utility types: went from needing the code to writing a new version.

## What to fix

- Reject with `new Error(...)`, never plain text, and read `.message`. Missed in Q1 and Q3.
- Inside a callback, use `reject`, not `throw`.
- Names: microtask queue (promises), macrotask queue (`setTimeout`).
- Code answers were pasted in, so it's not confirmed they were written from memory. The Day 7 timed test will show it.
- Program fixes still open:
  - `22_fetch_users.js`: no 1-second wait; `1000` is passed to `new Promise`, not `setTimeout`.
  - `34_shapes.ts`: `area()` still has a body that throws; make it `abstract area(): number;`.
  - `35_bank_account.ts`: `acc.withdraw` is still missing its brackets.

## Added to revision list

- `reject(new Error(...))`: not plain text, and not `throw` inside a callback
- Still open from Day 5, not tested today: strict mode, writing `once` from memory
