# Day 3 - Arrays, objects, Map, Set, destructuring, spread

## map / filter / forEach / reduce

```js
const nums = [1, 2, 3, 4];
nums.map(n => n * 2);              // [2, 4, 6, 8]  new array, same length
nums.filter(n => n % 2 === 0);     // [2, 4]        new array, kept items
nums.forEach(n => n * 2);          // undefined     ALWAYS undefined
nums.reduce((acc, n) => acc + n, 0); // 10          one value
// nums is still [1, 2, 3, 4] - none of these change it by themselves
```

- `map`: transform every item. `filter`: keep some. `reduce`: fold into one value.
- `forEach`: only for side effects (logging, pushing elsewhere). You can't `break` out of it.
- `reduce` on an empty array with no initial value throws `TypeError`. Always pass the initial value.
- Chaining: filter first, then transform: `orders.filter(o => o.status === "PAID").reduce((s, o) => s + o.amount, 0)`

## slice vs splice

```js
const arr = [10, 20, 30, 40, 50];
arr.slice(1, 3);     // [20, 30]  copy from index 1 up to (not incl.) 3; arr unchanged
arr.splice(1, 2);    // [20, 30]  REMOVES 2 items starting at index 1
// arr is now [10, 40, 50]
arr.splice(1, 0, "X"); // inserts: [10, "X", 40, 50]
```

`splice(start, deleteCount, ...itemsToInsert)` changes the original. Memory trick: s**p**lice = **p**ermanent.

## sort

```js
[10, 2, 1, 25].sort();                // [1, 10, 2, 25]  compares as STRINGS
[10, 2, 1, 25].sort((a, b) => a - b); // [1, 2, 10, 25]
[10, 2, 1, 25].sort((a, b) => b - a); // [25, 10, 2, 1]
```

`sort` changes the original array. Use `toSorted()` or `[...arr].sort()` for a copy.

## Object vs Map vs Set

```js
const obj = {}; obj[1] = "a"; obj["1"] = "b";   // { '1': 'b' } - keys become strings
const m = new Map([[1, "a"], ["1", "b"]]);      // 2 entries - keys keep their type
m.get(1); m.set("x", 9); m.has("x"); m.size;

const s = new Set([1, 2, 2, 3]);                // Set(3) {1, 2, 3}
[...s];                                         // [1, 2, 3] - back to an array
new Set([{ id: 1 }, { id: 1 }]).size;           // 2 - objects compared by reference
```

Pick a `Map` when keys aren't strings, or you add/remove often and need `size`.

## Destructuring

```js
const { name, age = 25, city: town } = user;  // city: town READS user.city INTO town
// user is unchanged; there is no variable called city
const [first, , third] = [1, 2, 3];
[a, b] = [b, a];                              // swap
```

## Spread - shallow copy

```js
const copy = { ...original };
copy.name = "Sita";            // original.name unchanged
copy.address.city = "Pune";    // original.address.city ALSO changes - nested object is shared
const deep = structuredClone(original);  // full copy
```

Analogy: spread photocopies the top page; stapled-in pages are still the same sheets.

## My mistakes (Day 3 check-in)

- Said `forEach` changes the array. It returns `undefined` and changes nothing unless you assign inside it.
- Traced `splice(1, 2)` as removing 1 item. The second argument is a count.
- Said `{ city: town }` replaces the key. It only reads into a new variable.
- `remove duplicates` returned a `Set`; return `[...new Set(arr)]`.

## Interview one-liners

- `map` vs `forEach`: `map` returns a new array; `forEach` returns `undefined`.
- `slice` copies, `splice` mutates.
- Spread is a shallow copy; use `structuredClone` for deep.
