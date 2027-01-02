# Top 10 JavaScript coding questions

Practical problems like `getPaidTotals` from Mock 2, easiest first. Try each for 15 minutes before you open the answer.

## How to use this

1. Say your approach out loud in two sentences.
2. Write the code without AI.
3. Test the normal case, then the edge cases: empty list, one item, repeated values.
4. Say the time complexity.

| # | Question | Main skill | Level |
|---|---|---|---|
| 1 | Second largest number | Loop | Easy |
| 2 | First character that does not repeat | Counting | Easy |
| 3 | Split a list into chunks | `slice` | Easy |
| 4 | Group by any key | `reduce` | Easy |
| 5 | Compress a string | Loop | Medium |
| 6 | Join users with their orders | `Map` | Medium |
| 7 | Best-selling products | Nested data | Medium |
| 8 | Balanced brackets | Stack | Medium |
| 9 | Deep equal | Recursion | Hard |
| 10 | Build a comment tree | `Map`, references | Hard |

These ten are my pick of common interview patterns, not a list from one company. Questions you have already solved are left out.

## 1. Second largest number

**Question:** return the second largest **different** number in a list, without sorting. If there isn't one, return `null`.

```js
secondLargest([10, 5, 20, 20, 8]);
// 10

secondLargest([7, 7]);
// null
```

**Answer:** go through once, remembering the largest and the second largest.

```js
function secondLargest(numbers) {
  let first = -Infinity;
  let second = -Infinity;

  for (const n of numbers) {
    if (n > first) {
      second = first;
      first = n;
    } else if (n > second && n < first) {
      second = n;
    }
  }
  return second === -Infinity ? null : second;
}
```

- `n < first` skips repeats of the largest number.
- Time O(n). Sorting would be O(n log n).

## 2. First character that does not repeat

**Question:** return the first character that appears only once, or `null` if there isn't one.

```js
firstUnique("swiss");
// "w"

firstUnique("aabb");
// null
```

**Answer:** count every character, then go through the string again and return the first with a count of 1.

```js
function firstUnique(text) {
  const counts = new Map();
  for (const ch of text) counts.set(ch, (counts.get(ch) ?? 0) + 1);

  for (const ch of text) {
    if (counts.get(ch) === 1) return ch;
  }
  return null;
}
```

Two separate loops are O(n), not O(n²), because neither is inside the other.

## 3. Split a list into chunks

**Question:** split a list into groups of a given size. The last group may be smaller.

```js
chunk([1, 2, 3, 4, 5], 2);
// [[1, 2], [3, 4], [5]]
```

**Answer:** jump forward by `size` each time and take a `slice`.

```js
function chunk(list, size) {
  if (!Number.isInteger(size) || size <= 0) {
    throw new Error("Size must be a positive integer");
  }
  const result = [];
  for (let i = 0; i < list.length; i += size) {
    result.push(list.slice(i, i + size));
  }
  return result;
}
```

- Without the check, a size of `0` loops forever.
- `slice` stops at the end of the list by itself, so the last group needs no special case.

## 4. Group by any key

**Question:** group a list of objects by the key you are given.

```js
const people = [
  { name: "Asha", city: "Pune" },
  { name: "Ravi", city: "Delhi" },
  { name: "Sita", city: "Pune" },
];
groupBy(people, "city");
// {
//   Pune: [{ name: "Asha", ... }, { name: "Sita", ... }],
//   Delhi: [{ name: "Ravi", ... }]
// }
```

**Answer:** use `reduce`. Create the group the first time you see it, then add to it.

```js
function groupBy(list, key) {
  return list.reduce((groups, item) => {
    const name = item[key];
    groups[name] ??= [];
    groups[name].push(item);
    return groups;
  }, {});
}
```

- `??=` assigns only when the value is `null` or `undefined`.
- Modern JavaScript has `Object.groupBy(list, (item) => item.city)`. Mention it, then write your own.

## 5. Compress a string

**Question:** replace repeated characters with the character and its count. Leave single characters without a number.

```js
compress("aaabbc");
// "a3b2c"
```

**Answer:** count while the next character is the same. When it changes, write the group and start again.

```js
function compress(text) {
  let result = "";
  let count = 1;

  for (let i = 0; i < text.length; i++) {
    if (text[i] === text[i + 1]) {
      count++;
    } else {
      result += text[i] + (count > 1 ? count : "");
      count = 1;
    }
  }
  return result;
}
```

At the last character, `text[i + 1]` is `undefined`, so the final group is always written. Forgetting the last group is the usual bug here.

## 6. Join users with their orders

**Question:** you get users and orders from two APIs. Return each user with a list of their orders. Users with no orders get an empty list.

```js
const users = [{ id: 1, name: "Asha" }, { id: 2, name: "Ravi" }];
const orders = [
  { id: 101, userId: 1, amount: 500 },
  { id: 102, userId: 1, amount: 300 },
];
joinOrders(users, orders);
// [
//   { id: 1, name: "Asha", orders: [{ id: 101, ... }, { id: 102, ... }] },
//   { id: 2, name: "Ravi", orders: [] }
// ]
```

**Answer:** first put the orders into a `Map` by `userId`, then look up each user.

```js
function joinOrders(users, orders) {
  const byUser = new Map();
  for (const order of orders) {
    if (!byUser.has(order.userId)) byUser.set(order.userId, []);
    byUser.get(order.userId).push(order);
  }
  return users.map((user) => ({ ...user, orders: byUser.get(user.id) ?? [] }));
}
```

- Using `orders.filter(...)` inside `users.map(...)` works, but it is O(users x orders). With 10,000 of each, that is 100 million checks.
- With the `Map`, it is O(users + orders). Interviewers often ask for this improvement.

## 7. Best-selling products

**Question:** each order has a list of items. Return the top `n` product names by total quantity sold. If two are equal, sort them by name.

```js
const sales = [
  { id: 1, items: [{ name: "Pen", qty: 5 }, { name: "Book", qty: 2 }] },
  { id: 2, items: [{ name: "Book", qty: 4 }, { name: "Bag", qty: 1 }] },
];
topProducts(sales, 2);
// ["Book", "Pen"]
```

**Answer:** bring all items into one list with `flatMap`, add up the quantities, sort, then take the first `n`.

```js
function topProducts(orders, n) {
  const totals = new Map();
  for (const { name, qty } of orders.flatMap((order) => order.items)) {
    totals.set(name, (totals.get(name) ?? 0) + qty);
  }
  return [...totals]
    .sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0]))
    .slice(0, n)
    .map(([name]) => name);
}
```

`b[1] - a[1] || ...` works because equal totals give `0`, which is falsy, so the name decides.

## 8. Balanced brackets

**Question:** return `true` if every bracket is closed by the right type in the right order.

```js
isBalanced("{[()]}");
// true

isBalanced("(]");
// false

isBalanced("((");
// false
```

**Answer:** use a **stack**, like a pile of plates: the last one put on is the first one taken off. Add each opening bracket. For each closing one, the top of the pile must match.

```js
function isBalanced(text) {
  const pairs = { ")": "(", "]": "[", "}": "{" };
  const stack = [];

  for (const ch of text) {
    if ("([{".includes(ch)) {
      stack.push(ch);
    } else if (ch in pairs && stack.pop() !== pairs[ch]) {
      return false;
    }
  }
  return stack.length === 0;
}
```

- The last line catches brackets that were never closed, like `"(("`.
- Counting the brackets is not enough: `"(]"` and `"([)]"` need the order.

## 9. Deep equal

**Question:** return `true` if two values have the same content, including nested objects and arrays.

```js
deepEqual({ a: 1, b: { c: [1, 2] } }, { b: { c: [1, 2] }, a: 1 });
// true

deepEqual({ a: 1 }, { a: 1, b: undefined });
// false
```

**Answer:** if both are objects, compare the number of keys, then compare each value with the same function.

```js
function deepEqual(a, b) {
  if (Object.is(a, b)) return true;
  if (typeof a !== "object" || typeof b !== "object" || a === null || b === null) {
    return false;
  }
  if (Array.isArray(a) !== Array.isArray(b)) return false;

  const keys = Object.keys(a);
  if (keys.length !== Object.keys(b).length) return false;
  return keys.every((key) => Object.hasOwn(b, key) && deepEqual(a[key], b[key]));
}
```

- `Object.is` treats `NaN` as equal to `NaN`, which `===` does not.
- Comparing `JSON.stringify` results fails when the keys are in a different order.
- This version does not handle `Date`, `Map` or objects that point to themselves. Say so before they ask.

## 10. Build a comment tree

**Question:** the API returns a flat list of comments. Turn it into a tree, where each comment has a `replies` list. Top-level comments have `parentId: null`.

```js
const comments = [
  { id: 1, parentId: null, text: "Nice post" },
  { id: 2, parentId: 1, text: "Agreed" },
  { id: 3, parentId: 2, text: "Me too" },
  { id: 4, parentId: null, text: "Thanks" },
];
buildTree(comments);
// 1 Nice post
//   2 Agreed
//     3 Me too
// 4 Thanks
```

**Answer:** make a copy of every comment in a `Map` by id. Then put each one into its parent's `replies`, or into the top level.

```js
function buildTree(comments) {
  const byId = new Map(comments.map((c) => [c.id, { ...c, replies: [] }]));
  const roots = [];

  for (const node of byId.values()) {
    const parent = byId.get(node.parentId);
    if (parent) parent.replies.push(node);
    else roots.push(node);
  }
  return roots;
}
```

- It works even when a reply comes before its parent in the list, because the `Map` is filled first.
- The tree builds itself because `replies` holds **references**. Adding to a comment later also updates it inside its parent.
- A comment whose parent is missing becomes top level. Ask the interviewer if that is what they want.
- Time O(n).

## Things to remember

- **Need to count or look something up?** Use a `Map`.
- **Nested data of any depth?** Use recursion.
- **Matching pairs or "last opened, first closed"?** Use a stack.
- **A loop inside a loop?** Ask whether a `Map` can replace the inner one.
- **Before you finish:** check the empty list, one item and repeated values.
