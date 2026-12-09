# Day 03 Check-in - 2026-12-09

**Day's topics:** arrays (`map`, `filter`, `forEach`, `reduce`, `slice`, `splice`, `sort`), objects, `Map`, `Set`, destructuring, spread; programs: word count, remove duplicates, filter evens, group names
**Phani's report:** All four Day 3 programs written. Destructuring swap practice in `03_swap_numbers.js` not added. Check-in taken before a code review.

## Questions and answers

| # | Topic | Question | Answer (summary) | Score | Feedback |
|---|---|---|---|---|---|
| 1 | `map` / `filter` / `forEach` | Output of `map(n => n * 2)`, `filter(even)`, `forEach(n => n * 2)` and the original array; when to use `map` vs `forEach` | `[2,4,6,8]`, `[2,4]`, then `[2,4,6,8]` for `c` and for `nums`. Said `forEach` changes the original array | 2 | `a` and `b` right. `c` is **`undefined`**: `forEach` always returns `undefined`. `nums` is unchanged, `[1, 2, 3, 4]`: `n * 2` calculates a value and throws it away; nothing is assigned back. Use `map` to build a new array, `forEach` only for side effects (logging, pushing elsewhere) |
| 2 | `reduce` | Sum of `[100, 250, 50]`; empty array with and without an initial value; what the `0` does | `400`, `0`, `TypeError: Reduce of empty array with no initial value`; `0` is the accumulator's starting value | 5 | Complete and precise |
| 3 | `slice` vs `splice` | Trace `slice(1, 3)` then `splice(1, 2)` on `[10, 20, 30, 40, 50]` | `[20, 30]`, original unchanged - correct. Then `[20]` and `[20]`. Difference explained correctly (slice copies, splice mutates) | 3 | Concept right, trace wrong. `splice(start, deleteCount)`: `splice(1, 2)` removes **2** items from index 1, so it returns `[20, 30]` and `arr` becomes `[10, 40, 50]` |
| 4 | `sort` | `[10, 2, 1, 25].sort()` with and without a compare function; why; descending | After a follow-up: `[1, 10, 2, 25]`, `[1, 2, 10, 25]`; compares first digits; `b.sort((x, y) => y - x)` | 4 | Correct. Precise reason: without a compare function, `sort` converts items to **strings** and compares them character by character, so `"10"` comes before `"2"`. First answer gave two different outputs for line 1 |
| 5 | Object vs `Map` | `obj[1]` and `obj["1"]`; `Map` with `1` and `"1"`; why pick a `Map` | `{ '1': 'string one' }`, `2`, `one`. Map has `size`/`get`/`set`/`has`; object keys must be strings, Map keys can be any type | 5 | All correct. Also worth saying: a Map keeps insertion order and is directly iterable with `for...of` |
| 6 | `Set` | Size of `new Set([1,2,2,3,1])`; spread to array; Set of two `{ id: 1 }` objects | `3`, `[1, 2, 3]`, `2`. After a follow-up: Set compares objects by reference, not value | 4 | Correct. First said objects "can be removed" (meant "can't"). Each `{ }` literal creates a new object at a new reference, so they are never equal |
| 7 | Destructuring | `{ name, age = 25, city: town }`; then `console.log(city)`; `[a, b] = [b, a]` | `Ravi 25 Hyderabad`; `ReferenceError`; `8 4`. Said `city: town` "replaces the city key" so city no longer exists | 3 | Outputs right, reason wrong. `city: town` **reads** `user.city` into a new variable called `town`; the object is untouched (`user.city` is still `"Hyderabad"`). The `ReferenceError` happens because no variable named `city` was ever declared |
| 8 | Spread (shallow copy) | Change `copy.name` and `copy.address.city` after `{ ...original }` | `Ravi`, `Bangalore`; spread copies the top level, nested objects are shared by reference | 5 | Correct with the right reason. Deep copy: `structuredClone(original)` |
| 9 | Write code: group with `reduce` | `groupByFirstLetter(names)` using `reduce`; explain what the accumulator holds | Correct `reduce` with an `{}` initial value, creates the array when missing, pushes, returns `acc` | 4 | Code correct. Skipped the second part: the accumulator is the object built so far, e.g. after "Ravi", "Rahul" it is `{ R: ['Ravi', 'Rahul'] }` |
| 10 | Chaining | One expression for the total of `"PAID"` orders; what if `map` comes before `filter` | `orders.filter(o => o.status === "PAID").reduce((sum, o) => sum + o.amount, 0)` = `800` | 4 | Code correct. Skipped the second part: if you `map(o => o.amount)` first, the array is just numbers and `status` is gone, so the filter can no longer check it. Filter first, then transform |

## Topic scores

| Topic | Score | Status |
|---|---|---|
| `map` / `filter` / `forEach` (mutation, return values) | 2 | Redo before the Day 4 check-in |
| `reduce` | 5 | Move on |
| `slice` vs `splice` (tracing `splice`) | 3 | Revise within 2 days |
| `sort` | 4 | Move on |
| Object vs `Map` | 5 | Move on |
| `Set` and references | 4 | Move on |
| Destructuring (renaming) | 3 | Revise within 2 days |
| Spread / shallow copy | 5 | Move on |
| Writing `reduce` | 4 | Move on |
| Chaining `filter` + `reduce` | 4 | Move on |

**Average:** 3.9 / 5
**Decision:** Move on to Day 4, but first do the "Day 3 redo" block in the plan (forEach redo, program fixes). `forEach` gets re-tested in the Day 4 check-in.

## What went well

- `reduce` (including the empty-array `TypeError`), `Map` vs object and shallow copy were precise, with real reasons.
- Wrote `reduce` grouping and `filter` + `reduce` chaining from memory, both correct first time.
- Good follow-up answers on `sort` and `Set`.

## What to fix

- `forEach` returns `undefined` and doesn't change the array by itself. This matters every day in React (`map` to render lists).
- Trace `splice(start, deleteCount)` with the real numbers, not the idea.
- **Answer every part** - Q9 and Q10 skipped the "explain" half. Same habit as Day 1 and Day 2.
- Code review (Day 3 programs):
  - `13_remove_duplicates.js` prints a `Set`, but the expected output is an array: return `[...new Set(arr)]`.
  - `13` and `14` print instead of return - return vs print again.
  - `14_filter_even.js` uses `==`; use `===`.
  - `15_group_names.js` builds a `Map`, but the expected output is a plain object `{ R: [...] }`. Your interview `reduce` version is the right one - put it in the file. The orders line at the bottom has `acc + sum` (adds whole objects); it needs `acc + order.amount`.
  - The destructuring swap in `03_swap_numbers.js` (Day 3 task 3) is not done.
- `.vscode/settings.json` now has `"chat.disableAIFeatures": false`, which turns AI chat back on in the practice repo. Set it back to `true` unless you turned it on for a reason.

## Added to revision list

- `forEach` returns `undefined`, doesn't mutate by itself (2)
- `splice(start, deleteCount)` tracing (3)
- Destructuring rename `{ city: town }` (3)

## Day 3 redo review - 2026-12-10

| Redo task | Status |
|---|---|
| 1. `forEach` vs `map` proof + `js-ts/learn/03-arrays.md` | Not found - no notes file |
| 2. Trace `splice` | No file to check (re-tested in the Day 4 check-in) |
| 3. `13_remove_duplicates.js` returns an array | **Not fixed** - returns the `Set`, prints `Set(4) { 1, 2, 3, 4 }`. Needs `return [...new Set(arr)];` |
| 4. `14_filter_even.js` return + `===` | Half done - `===` fixed, still prints inside the function |
| 5. `15_group_names.js` with `reduce` + orders fix | Done - returns `{ R: [...], A: [...], S: [...] }`, orders total is `800`. Nothing is printed, though: add `console.log` for both results and delete the old commented-out Map code |
| 6. Destructuring swap in `03_swap_numbers.js` | Done - prints `4 8` then `8 4` |
| 7. Notes `02-functions.md`, `02-switch.md`, `03-arrays.md` | **Not done** (third time on the list) |
| 8. `chat.disableAIFeatures: true` | Done |
| 9. Commit and push | Redo changes not committed yet |

**Decision:** Start Day 4 after the three small code fixes (13, 14, 15 printing). Write the three notes files before the Day 4 check-in - they're due now.
