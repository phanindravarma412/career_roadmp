# Day 5 - Scope, hoisting, closures, this

## Scope

- **Global**: outside every function.
- **Function**: inside a function - `var` lives here.
- **Block**: inside `{ }` - `let` and `const` live here.

Scope chain: an inner function can read outer variables, never the other way round. Lookup goes inner -> outer -> global -> `ReferenceError`.

Analogy: a `let` key opens one room; a `var` key opens every room on that floor (the function).

## Hoisting table

JS reads all declarations first (setup phase), then runs the code.

| Declared with | Hoisted? | Before its line |
|---|---|---|
| `var x` | yes, set to `undefined` | `undefined` |
| `let x` / `const x` | yes, not initialised (TDZ) | `ReferenceError: Cannot access 'x' before initialization` |
| `function f() {}` | yes, whole function | works |
| `const f = () => {}` | follows `const` | `ReferenceError` |

**TDZ (temporal dead zone)**: from the start of the scope until the `let`/`const` line.

## Closures

A closure is a function plus the variables it remembers from where it was created, even after the outer function has returned.

```js
function makeCounter() {
  let count = 0;
  return {
    increment: () => count++,
    decrement: () => count--,
    value: () => count,
  };
}
const c = makeCounter(); c.increment(); c.increment(); c.decrement();
c.value();   // 1 - count can only change through these functions
```

- Closures capture the **variable**, not a snapshot of its value.
- Each call to the outer function makes fresh variables (two counters, two counts).
- The variable stays alive while a function still refers to it, then is garbage-collected.

Analogy: a backpack the function carries out of the room - holding the real items, not photos.

### The loop trap

```js
for (var i = 0; i < 3; i++) setTimeout(() => console.log(i));  // 3 3 3 - one shared i
for (let j = 0; j < 3; j++) setTimeout(() => console.log(j));  // 0 1 2 - a new j per iteration
```

Callbacks run after the loop finishes. Fix without `let`: an IIFE `(v => setTimeout(() => console.log(v)))(i)`.

### once and memoize

```js
function once(fn) {
  let called = false, result;
  return (...args) => {
    if (!called) { called = true; result = fn(...args); }
    return result;   // same answer every time
  };
}

function memoize(fn) {
  const cache = new Map();       // one cache per memoize() call
  return (...args) => {
    const key = JSON.stringify(args);   // all args, not just the first
    if (!cache.has(key)) cache.set(key, fn(...args));
    return cache.get(key);
  };
}
```

Arrow functions have no `arguments` - use `...args`.

## this

`this` depends on **how a function is called**, not where it's written.

| Call | `this` |
|---|---|
| `obj.method()` | `obj` |
| `fn()` plain | `undefined` in strict mode and in classes (`globalThis` in sloppy) |
| `new Fn()` | the new object |
| `fn.call(obj, a, b)` / `fn.apply(obj, [a, b])` | `obj`, runs now |
| `fn.bind(obj)` | returns a new function with `this` fixed, to call later |
| arrow function | the `this` of the surrounding code |

An object literal's `{ }` is not a scope, so an arrow function inside it does not get the object.

### Losing this

```js
const dep = acc.deposit;
dep(100);   // TypeError: Cannot read properties of undefined (reading '#balance')

const dep1 = acc.deposit.bind(acc);       // safe to pass around
const dep2 = amount => acc.deposit(amount);
acc.deposit.call(acc, 100);               // works, but dep itself stays broken
```

Callbacks lose `this` too - `map(function () {...})` calls it as a plain function. Fix: arrow function, `.bind(this)`, or `map`'s second argument `thisArg`.

Memory line: **call = call now, bind = bind now, call later.**

## My mistakes (Day 5 check-in)

- Forgot that once a line throws, the lines after it never run.
- Said "in strict mode" for code inside a class - class code is always strict.
- Hedged on correct answers ("most likely", "maybe").
