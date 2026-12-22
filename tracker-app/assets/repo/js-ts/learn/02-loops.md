# Day 2 - Loops

## for - when you need the index or a count

```js
for (let i = 1; i <= 10; i++) {
  console.log(`7 x ${i} = ${7 * i}`);
}
```

Use `let i`, not `var i` (Day 5: `var` leaks out of the loop and is shared by every iteration).

## while - when you don't know how many times

```js
let n = 1234, sum = 0;
while (n > 0) {
  sum += n % 10;          // last digit
  n = Math.floor(n / 10); // drop last digit
}
// sum = 10
```

Make sure the condition becomes false, or it loops forever.

## for...of vs for...in

```js
const fruits = ["apple", "mango"];
for (const f of fruits) console.log(f);   // apple, mango   - VALUES
for (const i in fruits) console.log(i);   // "0", "1"       - KEYS (as strings)

const user = { name: "Ravi", age: 25 };
for (const key in user) console.log(key, user[key]);  // name Ravi, age 25
// for (const x of user)  -> TypeError: user is not iterable
```

- `for...of`: values of arrays, strings, `Map`, `Set`. Use this for arrays.
- `for...in`: keys of an object. Avoid it on arrays.

Memory trick: "of" gives you the stuff **of** the list; "in" gives the names **in** the object.

## break and continue

```js
for (const n of [1, 2, 3, 4, 5]) {
  if (n === 2) continue;  // skip this one
  if (n === 4) break;     // stop the loop
  console.log(n);         // 1, 3
}
```

## Nested loop - tables 1 to 10

```js
for (let t = 1; t <= 10; t++) {
  for (let i = 1; i <= 10; i++) {
    console.log(`${t} x ${i} = ${t * i}`);
  }
}
```

## My mistakes (Day 2)

- Repeated lines instead of a loop in the multiplication table.
- A function parameter named the same as an outer variable (`number`) shadowed it - pick a different name.

## Interview one-liners

- `for...of` iterates values of iterables; `for...in` iterates an object's keys.
- Loops vs `forEach`: you can `break` out of a loop, but not out of `forEach`.
