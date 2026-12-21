# Day 2 - Functions

## Three ways to write one

```js
function add(a, b) { return a + b; }        // declaration - hoisted whole
const add2 = function (a, b) { return a + b; };  // expression - not callable above its line
const add3 = (a, b) => a + b;               // arrow - implicit return on one line
```

Arrow function rules:
- One expression without `{ }` returns it automatically: `n => n * 2`
- With `{ }` you must write `return`: `n => { return n * 2; }`
- Returning an object needs brackets: `() => ({ id: 1 })`
- No `this` of its own (Day 5)

## Default parameters

```js
function greet(name = "Guest") {
  return `Hello ${name}`;
}
greet();          // "Hello Guest"
greet("Ravi");    // "Hello Ravi"
greet(undefined); // "Hello Guest"  - undefined triggers the default
greet(null);      // "Hello null"   - null does not
```

## Return vs print

A function should **return** a value; the caller decides what to do with it.

```js
// Bad - can only ever print
function square(n) { console.log(n * n); }
const x = square(4);   // prints 16, but x is undefined

// Good - reusable
function square(n) { return n * n; }
console.log(square(4));        // 16
const total = square(4) + 1;   // 17
```

A function with no `return` returns `undefined`.

Analogy: a calculator that shows the answer on its screen (print) vs one that hands you the number on paper (return). Only the paper can be used in the next sum.

## Reuse instead of repeating

```js
const reverse = s => s.split("").reverse().join("");
const isPalindrome = s => s.toLowerCase() === reverse(s.toLowerCase());
```

## My mistakes (Day 2 check-in)

- All six Day 2 programs printed inside the function. Return, then print outside.
- Return vs print came up twice before it stuck.

## Interview one-liners

- Declaration vs expression: declarations are hoisted whole; expressions follow their variable's hoisting rule.
- Arrow vs regular: arrows have no own `this` or `arguments`, and can't be used with `new`.
