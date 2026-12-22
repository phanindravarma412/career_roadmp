# Day 1 - Variables, types, operators

## Variables

A variable is a named container for data.

```js
let num = 5;          // can be reassigned
const PI = 3.14;      // cannot be reassigned
var old = 1;          // old style - avoid
```

| | `var` | `let` | `const` |
|---|---|---|---|
| Scope | function | block `{ }` | block `{ }` |
| Reassign | yes | yes | no |
| Before its line | `undefined` | `ReferenceError` | `ReferenceError` |

Default to `const`. Use `let` only when the value must change. Never `var`.

`const` stops reassignment, not mutation: `const arr = [1]; arr.push(2);` works.

## Data types

Primitives: `number`, `string`, `boolean`, `undefined`, `null`, `bigint`, `symbol`. Everything else is an `object` (arrays and functions too).

```js
typeof 5          // "number"  (JS has no int/float - one number type)
typeof "hi"       // "string"
typeof undefined  // "undefined"
typeof null       // "object"  (a famous old bug)
typeof []         // "object"  -> use Array.isArray([])
```

`undefined` = "nothing was assigned". `null` = "I set it to empty on purpose".

## Operators

```js
7 / 2             // 3.5  (no integer division)
Math.floor(7 / 2) // 3
7 % 2             // 1    (remainder - odd/even checks)
2 ** 3            // 8
"5" + 1           // "51" (+ with a string joins)
"5" - 1           // 4    (- converts to number)
```

`==` converts types before comparing; `===` doesn't. Always use `===`.

```js
0 == "0"    // true
0 === "0"   // false
```

## Template strings

```js
const c = 100;
console.log(`${c}°C = ${c * 9 / 5 + 32}°F`);  // 100°C = 212°F
```

Backticks, and `${}` takes any expression.

## My mistakes (Day 1 check-in)

- Said `int`. JS has only `number`.
- Gave general reasons ("memory", "security"). Give the technical one: `const` prevents reassignment bugs.

## Interview one-liners

- `let` vs `const`: both block-scoped; `const` can't be reassigned, but its object can still change.
- `==` vs `===`: `==` converts types first; `===` compares type and value.
