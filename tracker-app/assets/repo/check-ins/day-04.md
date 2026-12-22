# Day 04 Check-in - 2026-12-20

**Day's topics:** classes (`new`, fields, methods), getters and `static`, the 4 OOP ideas, composition vs inheritance, prototypes, modules; retests from Day 3: `forEach`, `splice`
**Phani's report:** Programs 16 (Contact), 17 (Shapes) and 18 (BankAccount) written. `main.js` for Shapes skipped on purpose ("I know how"). Asked for questions one at a time.

## Questions and answers

| # | Topic | Question | Answer (summary) | Score | Feedback |
|---|---|---|---|---|---|
| 1 | `new`, prototype | `a.greet === b.greet`, `a === b`, `hasOwnProperty` for field vs method | `true`, `false`, `true false`; methods live on `Contact.prototype`, fields on the instance | 5 | Correct with reasons. Say `Contact.prototype`, not "prototype of the class object" |
| 2 | Getters | `acc.balance()` | `TypeError: not a function`; a getter acts as a property | 4 | Missing the mechanism: the getter runs and returns `1500`, then `1500()` throws |
| 3 | Getter-only + strict mode | Why `acc.balance = 99999` failed silently; does an ES module change it | Sloppy mode -> silent (right). Said nothing changes in ESM because class code is strict | 3 | (b) wrong. The assignment is at the file's top level, not inside the class. CommonJS top level is sloppy -> silent; ESM is strict -> `TypeError`. His own run disproved the claim |
| 4 | `static` | `contact.fromJSON(...)`; when to use `static` | "Might throw"; static is "for the class" | 3 | Definite answer: `TypeError: contact.fromJSON is not a function` - static lives on `Contact`, not `Contact.prototype`. Test for static: does the method need `this` (one object's data)? `fromJSON` runs before any object exists |
| 5 | Private fields | `acc.#balance` from outside: what and when; `_balance` vs `#balance` | `SyntaxError` | 2 | Timing skipped: parse time, nothing in the file runs. Second part skipped: `_balance` is a convention anyone can change; `#balance` is enforced by the language |
| 6 | Inheritance | `this` before `super()`; no constructor in a child | `ReferenceError`; default `constructor(...args) { super(...args) }` | 4 | Why: the parent creates the object, so `this` doesn't exist until `super()` returns. Trace the `7`: `Shape` ignores it -> `radius` undefined -> `area()` is `NaN` |
| 7 | Polymorphism, abstraction | Why the loop finds the right `area`; Triangle without `area()` | Prototype chain picks it; inherits `Shape.area`, which throws as a safeguard | 4 | Concepts right, but didn't name them: polymorphism and abstraction |
| 8 | Composition vs inheritance | `Car`/`Engine` both ways; which to pick | Both correct; composition because a car has an engine | 4 | Said "loose coupling" while hardcoding `new Engine()`. Pass the engine into the constructor to make it real |
| 9 | Prototypes | `getPrototypeOf` checks, `typeof Circle`, `toString` lookup | `true`, `false`, `function`, `[object Object]`; found on `Object.prototype` | 5 | Correct. The chain starts at the object itself (`circle`) |
| 10 | Modules | Named + default export/import; the `MODULE_TYPELESS_PACKAGE_JSON` warning; CommonJS version | All code correct; fix is `"type": "module"` | 4 | Skipped what the warning means: Node parsed as CJS, failed on `export`, re-parsed as ESM. It found `~/package.json`; the nearest `package.json` wins. `.mjs` also works |
| 11 | `forEach` (Day 3 retest) | Return of `forEach`, `map`, and `forEach` that assigns `prices[i]` | `undefined`, `[110, 210, 310]`, `[200, 400, 600]` | 4 | All correct (was 2 on Day 3). Reasons skipped |
| 12 | `splice` (Day 3 retest) | `splice(2, 2, "X")` on `a`-`e` | `["c", "d"]`, `["a", "b", "X", "e"]` | 4 | Correct (was 3 on Day 3). Skipped the arguments: start index, delete count, items to insert |

## Topic scores

| Topic | Score | Status |
|---|---|---|
| `new`, fields vs methods | 5 | Move on |
| Getters | 4 | Move on |
| Strict vs sloppy mode (where code runs decides) | 3 | Revise within 2 days |
| `static` (when and why) | 3 | Revise within 2 days |
| Private fields (`#` vs `_`, parse-time error) | 2 | Redo before the Day 5 check-in |
| Inheritance, `super` | 4 | Move on |
| Polymorphism, abstraction (naming them) | 4 | Move on |
| Composition vs inheritance | 4 | Move on |
| Prototype chain | 5 | Move on |
| Modules | 4 | Move on |
| `forEach` (retest) | 4 | Move on - fixed since Day 3 |
| `splice` (retest) | 4 | Move on - fixed since Day 3 |

**Average:** 3.8 / 5
**Decision:** Move on to Day 5 after the code fixes and the overdue notes below. Private fields, `static` and strict mode get re-tested in the Day 5 check-in.

## What went well

- Prototype model is solid: methods on the prototype, fields on the instance, full lookup chain (Q1, Q9).
- Both Day 3 weak spots fixed: `forEach` 2 -> 4, `splice` 3 -> 4.
- `BankAccount` passes every expected output; `#balance` + getter-only done right.
- Composition and the default child constructor written correctly from memory.

## What to fix

- **Answer every part.** Q5, Q7, Q10, Q11 and Q12 skipped the "why" or the second half. Same habit as Days 1-3.
- Say answers definitely. "It might throw, maybe" scores lower than the same idea said with certainty.
- Back up buzzwords with a line of code ("loose coupling" -> show the injected engine).
- Q8-Q10 came in as pasted, pre-formatted blocks. Type answers directly in a check-in.
- Code review (Day 4 programs):
  - `16_basic_classes.js`: rename `toJson` -> `toJSON` (`JSON.stringify` calls it by that exact name); use `phone` not `phoneNumber` (the spec input loses the phone silently); print `contact2 instanceof Contact`.
  - `17_shapes.js`: round with `.toFixed(2)` -> `153.94`; message `area() not implemented`. `main.js` skipped by choice.
  - `18_bankaccount.js`: `withdraw(-50)` prints "Insufficient balance"; check `amount > 0` first with its own message.
  - Add `package.json` with `"type": "module"` in `js-ts/programs/`.
- Notes still missing: `js-ts/learn/04-oop.md` (Day 4 task 9) and, from Day 3, `02-functions.md`, `02-switch.md`, `03-arrays.md` (now four times on the list).
- Day 4 programs not committed.

## Added to revision list

- Private fields: `SyntaxError` at parse time; `#` enforced vs `_` convention (2)
- `static`: lives on the class; use when the method doesn't need `this` (3)
- Strict mode is decided by where the code runs, not where the property was defined (3)
