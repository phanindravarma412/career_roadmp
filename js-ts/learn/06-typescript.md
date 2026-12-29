# Day 6 - TypeScript

TypeScript is JavaScript plus types. Types are checked **before** the program runs, then removed.

Analogy: a spell-checker. It flags mistakes while you write, and is not part of the printed page.

| Command (from `js-ts/`) | Does |
|---|---|
| `npx tsc --noEmit` | Checks types only. No output = no errors |
| `npx tsx programs/file.ts` | Runs the file **without** checking types |

Reading an error: `Argument of type 'string'` (what you gave) `is not assignable to parameter of type 'number'` (what was expected).

## 1. Basic types

```ts
let age: number = 25;
function totalMarks(marks: number[]): number { ... }
```

Label function parameters; let TypeScript **infer** simple variables (`let city = "Hyderabad"` is already `string`).

## 2. interface vs type

```ts
interface Student { name: string; marks: number[] }
type PaymentStatus = "paid" | "pending" | "failed";
```

| | `interface` | `type` |
|---|---|---|
| Object shape | yes | yes |
| Union | no | yes |
| Extend | `extends` | `&` |
| Declared twice | merges | error |

Rule: `interface` for objects, `type` for everything else.

## 3. Optional fields

`marks?: number[]` can be left out, so reading it gives `number[] | undefined`. The `?` moves the responsibility from the caller to the function, so check first and return early:

```ts
if (!student.marks) return `${student.name} has no marks yet`;
```

## 4. Union types

`string | number` means one or the other. Until you check, only what works on **both** is allowed.

A `switch` that handles every value needs no `default`. Leaving it out is safer: add `"refunded"` later and `tsc` points to the function that doesn't handle it.

## 5. Narrowing

Check, return, and what's left is the other type.

| Check | For | Example |
|---|---|---|
| `typeof` | basic values | `typeof price === "string"` |
| `in` | plain objects | `"breed" in pet` (name in quotes) |
| `instanceof` | class objects | `error instanceof Error` |

`instanceof` can't check an interface: interfaces are gone at run time, classes are not.

## 6. unknown vs any

Both accept every value. `any` turns checking off; `unknown` makes you narrow first. Analogy: a sealed parcel - `any` uses it unopened, `unknown` makes you look inside.

- `JSON.parse()` returns `any`. In strict mode, `error` in `catch (error)` is `unknown`.

## 7. Enums

```ts
enum OrderStatus { Placed = "PLACED", Shipped = "SHIPPED" }
nextStatus(OrderStatus.Placed);   // fine
nextStatus("PLACED");             // error, even though the text is the same
```

- An enum is a real object at run time; a union leaves nothing behind.
- Always give the values. Without them they are numbered `0, 1, 2`, and adding one in the middle shifts the rest.

## 8. Generics

```ts
function last<T>(items: T[]): T | undefined {
  return items[items.length - 1];
}
last([80, 95]);     // T = number
last(["Ravi"]);     // T = string

interface ApiResponse<T> { success: boolean; data: T }
```

`T` is a blank filled in on each call. `any` would forget the type; a generic remembers it.

## 9. keyof and typeof

```ts
const prices = { tea: 15, coffee: 30 };
type Item = keyof typeof prices;   // "tea" | "coffee"
```

`typeof` takes the shape of a real object; `keyof` takes its field names. Add a price and `Item` updates itself.

```ts
function getField<T, K extends keyof T>(obj: T, key: K): T[K] {
  return obj[key];
}
```

## 10. Utility types

| Tool | Result |
|---|---|
| `Partial<T>` / `Required<T>` | all fields optional / required |
| `Readonly<T>` | fields can't be reassigned |
| `Pick<T, keys>` / `Omit<T, keys>` | keep / remove these fields |
| `Record<K, V>` | object type with keys `K` and values `V` |

```ts
function updateContact(contact: Contact, changes: Partial<Omit<Contact, "id">>): Contact {
  return { ...contact, ...changes };   // later one wins
}
```

`id` is removed because it identifies the record. If it could change, the update could point at another contact or break links to this one.

## Classes in TypeScript

- List the fields at the top of the class before the constructor sets them.
- `readonly`: set only in the constructor (checked by `tsc` only).

```ts
abstract class Shape {
  abstract area(): number;   // no body: every child must write it
}
```

`new Shape()` is a compile error. In plain JavaScript it failed only when `area()` was called.

| | `extends` | `implements` |
|---|---|---|
| Gives you code | yes | no, only checks |
| How many | one class | many interfaces |

| | Checked by `tsc` | Hidden at run time |
|---|---|---|
| `private balance` | yes | no |
| `#balance` | yes | yes |

`acc.#balance` outside the class is a `SyntaxError`: **nothing** in the file runs, not even earlier lines. `acc.balance = 99999` (getter only) is a `TypeError` at run time, so earlier lines do run.

## My mistakes (Day 6)

- Expected `tsx` to show type errors. It doesn't; `tsc` does. `80 + "95" + 70` printed `809570`.
- Added a `default` to a `switch` that already handled every value.
- Return type wider than needed: `formatPrice` returns `number | string`, but it is always `string`.
- `abstract class Shape` with a normal `area()` that throws. The **method** must be `abstract` too, or children aren't forced to write it.
- `toJson` again instead of `toJSON` (also on Day 4).
- `acc.withdraw` without `()` does nothing, so that check was never tested.

## Interview one-liners

- **`any` vs `unknown`?** Both accept anything; `unknown` must be narrowed before use.
- **`interface` vs `type`?** Interfaces merge and extend; types can name unions.
- **`private` vs `#`?** `private` is compile-time only; `#` is enforced by JavaScript.
- **Why generics?** One function for many types, without losing the type.
- **Do types exist at run time?** No, so data from an API must still be checked.
