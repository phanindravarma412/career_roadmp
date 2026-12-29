# JS/TS cheatsheet (Days 1-7)

Quick reference. Longer explanations are in `js-ts/learn/` and `revision-notes.md`.

## 1. Basics

| Topic | Remember |
|---|---|
| Variables | `const` by default, `let` if it changes, never `var` |
| Primitives (7) | `string number bigint boolean undefined null symbol` |
| `typeof null` | `"object"` (old bug). Check arrays with `Array.isArray(x)` |
| Equality | Use `===`. `==` converts types first: `"5" == 5` is `true` |
| Loops | `for...of` gives values, `for...in` gives keys (as strings) |

## 2. Arrays

| Method | Returns | Changes the original? |
|---|---|---|
| `map(fn)` | New array, same length | No |
| `filter(fn)` | New array, matching items | No |
| `reduce(fn, start)` | One value | No |
| `forEach(fn)` | `undefined` | No |
| `slice(start, end)` | Copy, `end` not included | No |
| `splice(start, count)` | The removed items | Yes |
| `sort((a, b) => a - b)` | The same array, sorted | Yes |

```js
const names = ["Ravi", "Rahul", "Anil"];
const groups = names.reduce((acc, name) => {
  const key = name[0];
  if (!acc[key]) acc[key] = [];
  acc[key].push(name);
  return acc;
}, {});
console.log(groups);                     // { R: [ 'Ravi', 'Rahul' ], A: [ 'Anil' ] }
console.log([...new Set([1, 2, 2, 3])]); // [ 1, 2, 3 ]
console.log([10, 2, 1].sort());          // [ 1, 10, 2 ] - compared as text
```

`Map`: any type of key, plus `get set has delete size`. `Set`: unique values.

## 3. OOP (Day 4)

| Idea | One line | Example |
|---|---|---|
| Encapsulation | Hide data, change it only through methods | `#balance` |
| Inheritance | Child reuses the parent (is-a) | `class Circle extends Shape` |
| Polymorphism | Same method, different behaviour | `circle.area()`, `rect.area()` |
| Abstraction | Use it without knowing how it works | `shape.area()` |
| Composition | One object holds another (has-a) | `Car` has an `Engine` |

```js
class Account {
  #balance = 0;                          // private, even at runtime
  static bankName = "Divami Bank";       // belongs to the class
  get balance() { return this.#balance; } // read as acc.balance, no ()
  deposit(amount) {
    if (amount <= 0) throw new Error("Invalid amount");
    this.#balance += amount;
  }
}
class Savings extends Account {
  constructor(rate) {
    super();                             // must come before `this`
    this.rate = rate;
  }
}
const acc = new Savings(5);
acc.deposit(100);
console.log(acc.balance, acc.rate);      // 100 5
console.log(acc instanceof Account);     // true
console.log(Account.bankName);           // Divami Bank
```

`new`: makes an empty object, links it to the prototype, runs the constructor with `this` = that object, returns it.

## 4. Scope, hoisting, closures (Day 5)

| Declared with | Scope | Used before its line |
|---|---|---|
| `var` | Function | `undefined` |
| `let` / `const` | Block | `ReferenceError` (TDZ) |
| `function f() {}` | Function (block inside `{ }`) | Works |

**Closure:** a function plus the outer variables it remembers.

```js
function once(fn) {
  let called = false;
  let result;
  return function (...args) {
    if (!called) {
      called = true;
      result = fn(...args);
    }
    return result;
  };
}
const init = once(() => { console.log("Init"); return 42; });
console.log(init(), init());             // Init, then 42 42
```

Loop trap with `setTimeout`: `var i` prints `3 3 3`, `let i` prints `0 1 2`.

## 5. `this` (Day 5)

Ask: how was the function called?

| Call | `this` is |
|---|---|
| `user.greet()` | `user` |
| `const f = user.greet; f()` | `undefined` in strict mode |
| `new User()` | The new object |
| `f.call(obj, a)` / `f.apply(obj, [a])` | `obj`, runs now |
| `f.bind(obj)` | `obj`, returns a new function to call later |
| Arrow function | `this` from where it was written |

**Strict mode:** turns silent mistakes into errors (e.g. assigning to an undeclared variable). Always on in ES modules and classes; in other files, add `"use strict";` at the top.

## 6. Async and the event loop (Day 6)

**Order:** current code -> all microtasks (promises) -> one macrotask (`setTimeout`) -> microtasks again.

```js
console.log("1");
setTimeout(() => console.log("2"), 0);
Promise.resolve().then(() => console.log("3"));
console.log("4");                        // 1 4 3 2
```

```js
function getUser(id) {
  return new Promise((resolve, reject) => {
    setTimeout(() => {
      if (id > 0) resolve({ id });
      else reject(new Error("Invalid id")); // reject, not throw
    }, 100);
  });
}
try {
  const users = await Promise.all([getUser(1), getUser(2)]); // run together
  console.log(users);                    // [ { id: 1 }, { id: 2 } ]
  await getUser(-1);
} catch (error) {
  console.log(error.message);            // Invalid id
}
```

| | If one fails |
|---|---|
| `Promise.all` | Rejects straight away with that error |
| `Promise.allSettled` | Waits for all: `status` with `value` or `reason` |

`fetch` does not reject on 404 or 500, so check `response.ok`.

## 7. TypeScript (Day 6)

| Topic | Remember |
|---|---|
| `interface` | Object shapes; can be extended |
| `type` | Anything, including unions: `"PAID" \| "PENDING"` |
| `unknown` vs `any` | `unknown` makes you check first; `any` switches checking off |
| Narrowing | `typeof` (primitives), `in` (has a property), `instanceof` (classes) |
| Generic `<T>` | A type filled in when you call it |
| `keyof typeof obj` | Union of the object's keys |
| `private` vs `#` | `private` is checked only by TypeScript; `#` also at runtime |
| `abstract class` | Can hold shared code; can't be created with `new` |
| `implements` | Class promises to match an interface; gets no code from it |

```ts
interface User { id: number; name: string; email?: string }

type NewUser = Omit<User, "id">;         // without id
type UserUpdate = Partial<User>;         // all optional
type UserName = Pick<User, "name">;      // only name
type Stock = Record<string, number>;     // keys -> values

function last<T>(items: T[]): T | undefined {
  return items[items.length - 1];
}
function getLength(value: string | number): number {
  return typeof value === "string" ? value.length : value;
}
abstract class Shape {
  abstract area(): number;               // no body
}
class Square extends Shape {
  constructor(private readonly side: number) { super(); }
  area(): number { return this.side ** 2; }
}
const draft: NewUser = { name: "Ravi" };
const change: UserUpdate = { name: "Sita" };
const only: UserName = { name: "Anil" };
const stock: Stock = { tea: 10 };
console.log(draft, change, only, stock);
console.log(last([1, 2, 3]), getLength("hello"), new Square(4).area()); // 3 5 16
```

`tsx file.ts` runs without checking types. `tsc --noEmit` checks without running.

## 8. Copying and safe access (Day 7)

```ts
const original = { name: "Ravi", address: { city: "Hyderabad" } };
const shallow = { ...original };         // nested objects still shared
const deep = structuredClone(original);  // everything copied
shallow.address.city = "Pune";
console.log(original.address.city);      // Pune
console.log(deep.address.city);          // Hyderabad
```

| Code | Result |
|---|---|
| `user?.address?.city` | `undefined` instead of a crash if something is missing |
| `0 ?? 5` | `0` - falls back only on `null` / `undefined` |
| `0 \|\| 5` | `5` - falls back on any falsy value |

## 9. Node basics (Day 7)

| Code | Gives |
|---|---|
| `process.cwd()` | Folder you ran the command from |
| `process.argv[2]` | First word you typed after the file name |
| `path.join(a, b)` | A safe file path |
| `fs.readFileSync(file, "utf8")` | File text; then `JSON.parse(text)` |
| `fs.writeFileSync(file, text)` | Creates or replaces the file |

`npm install` downloads packages. `dependencies` are needed in production; `devDependencies` only while coding.
