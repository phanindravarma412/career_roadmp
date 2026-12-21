# Day 4 - Classes and OOP

## Classes and new

```js
class Contact {
  constructor(name, phone) { this.name = name; this.phone = phone; }  // fields
  greet() { return `Hi ${this.name}`; }                               // method
}
const a = new Contact("Ravi", "98765");
a instanceof Contact;   // true
```

What `new` does:
1. Makes an empty object
2. Links it to `Contact.prototype`
3. Runs the constructor with `this` = that object
4. Returns it

Fields are copied onto each object; methods live once on `Contact.prototype` and are shared. Analogy: every flat has its own sofa (fields), all flats share the one lift (methods).

## Getters, setters, static

```js
class BankAccount {
  #balance;                                    // private field
  constructor(b) { this.#balance = b; }
  get balance() { return this.#balance; }      // read like a field: acc.balance
  static fromJSON(o) { return new BankAccount(o.balance); }  // on the class
}
acc.balance;        // 1000
acc.balance();      // TypeError - getter returns 1000, then 1000() is called
acc.balance = 5;    // getter only: silent in sloppy mode, TypeError in strict
```

**`static` test:** does the method need `this` (one object's data)? No -> static. `fromJSON` runs before any object exists, so it's static. `acc.fromJSON()` is a `TypeError`, because the lookup goes `acc` -> `BankAccount.prototype` -> `Object.prototype` and never checks `BankAccount` itself.

## Private fields: `#` vs `_`

- `_balance`: a naming convention only. `acc._balance = 0` works.
- `#balance`: enforced by the language. Can't read, write or even name it outside the class.
- `acc.#balance` outside the class is a **SyntaxError at parse time**: the whole file is rejected and **nothing runs**, not even lines above it.

## Strict mode

Decided by **where the code is written**, not where the property was defined.
- Class bodies: always strict.
- ES modules (`"type": "module"` / `.mjs`): whole file strict.
- CommonJS top level: sloppy.

So `acc.balance = 5` at the top of a `.js` CommonJS file fails silently, but the same line inside a class method or an ES module throws.

## The 4 OOP ideas

| Idea | One line | Today's example |
|---|---|---|
| Encapsulation | Hide data; change it only through methods | `#balance` + `deposit`/`withdraw` |
| Inheritance | A child reuses a parent: `extends`, `super()` | `Circle extends Shape` |
| Polymorphism | Same method name, different behaviour per class | `circle.area()` vs `rect.area()` |
| Abstraction | Caller uses `area()` without knowing the formula | `Shape.area()` throws until overridden |

```js
class Circle extends Shape {
  constructor(r) { super(); this.r = r; }   // super() BEFORE this - the parent creates the object
  area() { return Math.PI * this.r ** 2; }
}
```

No constructor in a child = `constructor(...args) { super(...args); }` automatically.

## Composition vs inheritance

"Is-a" -> inheritance (`Circle` is a `Shape`). "Has-a" -> composition (`Car` has an `Engine`). Prefer has-a when unsure. Pass the part in to keep it swappable:

```js
class Car {
  constructor(engine) { this.engine = engine; }
  start() { this.engine.start(); }
}
new Car(new ElectricEngine());
```

## Prototypes

`class` is nicer syntax over functions + prototypes. `typeof Circle` is `"function"`.

Lookup for `circle.toString`: `circle` -> `Circle.prototype` -> `Shape.prototype` -> `Object.prototype` (found) -> `null`.

## Modules

```js
// shapes.js
export class Circle {}                 // named
export default class Shape {}          // default (one per file)
// main.js
import Shape, { Circle } from "./shapes.js";   // named must match; default can be any name

// CommonJS
module.exports = { Circle };
const { Circle } = require("./shapes.js");
```

Node treats `.js` as CommonJS unless the nearest `package.json` has `"type": "module"` (or the file is `.mjs`).

## My mistakes (Day 4 and 5 check-ins)

- `SyntaxError` timing - missed twice. It fails before anything runs.
- Thought ES modules don't change strict behaviour because "class code is strict" - but the assignment was outside the class.
- `toJson` instead of `toJSON`: `JSON.stringify` only calls the exact name `toJSON`.
- `.toFixed(2)` inside `area()` returns a string. Round when printing.
