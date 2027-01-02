# Mock 2 - JavaScript

Started 2027-01-01. 10 questions. Cover the answer, say yours out loud, then compare.

## Results

| # | Question | Result |
|---|---|---|
| 1 | Objects used as keys | Correct |
| 2 | Write `flattenObject` | Correct, approach not explained |
| 3 | `return` without `await` in `try` | Correct |
| 4 | Clicks on 1,000 rows | Correct, missed how to find the row |
| 5 | Write `withTimeout` | Did not know: learn |
| 6 | Debounce or throttle for reading position | Correct, one slip |
| 7 | Shared array on a prototype | Did not know: learn |
| 8 | Paid total per customer | Correct, well explained |
| 9 | Does `async` stop a page freezing? | Did not know: learn |
| 10 | Popup that slows the page down | Skipped |

## 1. Objects used as keys

**Question:** what does this print, and why?

```js
const scores = {};
const ravi = { id: 1 };
const sita = { id: 2 };

scores[ravi] = 50;
scores[sita] = 90;

console.log(scores[ravi]); // 90
```

**Answer:** it prints 90. Keys of a plain object can only be strings or symbols, so each object is converted to a string. Both become `"[object Object]"`, so the second line overwrites the first.

To use objects as keys, use a `Map`. It compares the objects themselves:

```js
const scores = new Map();
scores.set(ravi, 50);
scores.set(sita, 90);
console.log(scores.get(ravi)); // 50
```

## 2. Flatten a nested object

**Question:** write `flattenObject(obj)` so that `{ name: "Ravi", address: { city: "Hyderabad" } }` becomes `{ "name": "Ravi", "address.city": "Hyderabad" }`. It must work at any depth.

**Answer:** go through each key. If the value is a plain nested object, call the same function again with the path so far. Otherwise, save the value under the full path.

```js
function flattenObject(obj, parentKey = "", result = {}) {
  for (const [key, value] of Object.entries(obj)) {
    const currentKey = parentKey ? `${parentKey}.${key}` : key;

    if (typeof value === "object" && value !== null && !Array.isArray(value)) {
      flattenObject(value, currentKey, result);
    } else {
      result[currentKey] = value;
    }
  }
  return result;
}
```

- `value !== null` is needed because `typeof null` is `"object"`.
- Arrays are kept whole here. Ask the interviewer if they want `tags.0`, `tags.1` instead.
- Edge case: an empty object `{}` or a `Date` has no entries, so its key disappears from the result.

## 3. `return` without `await` inside `try`

**Question:** what does this print, and why?

```js
function fetchUser() {
  return Promise.reject(new Error("Network down"));
}

async function loadUser() {
  try {
    return fetchUser();
  } catch (error) {
    return "Guest";
  }
}

loadUser()
  .then((user) => console.log("User:", user))
  .catch((error) => console.log("Failed:", error.message));
```

**Answer:** it prints `Failed: Network down`.

- `fetchUser()` returns a rejected promise. It does not throw, so the `try` block finishes normally and `catch` never runs.
- `loadUser()` then takes on that rejection, so the outer `.catch` handles it.

**Fix:** write `return await fetchUser();`. With `await`, the rejection becomes an error inside the `try`, and the result is `User: Guest`.

## 4. Clicks on 1,000 rows

**Question:** a plain JavaScript page lists 1,000 orders, each with a Cancel button, and new rows are added while it is open. How would you handle the clicks, and why?

**Answer:** use **event delegation**: one listener on the list instead of 1,000 on the buttons. It works because a click **bubbles** up from the button to its parents.

```js
document.querySelector("#orders").addEventListener("click", (event) => {
  const button = event.target.closest(".cancel");
  if (!button) return; // clicked somewhere else in the list
  const row = button.closest("[data-order-id]");
  cancelOrder(row.dataset.orderId);
});
```

- One listener uses less memory than 1,000.
- Rows added later work without any extra code.
- `closest` is needed because the click may land on an icon inside the button.

## 5. Add a timeout to a promise

**Question:** write `withTimeout(promise, ms)`. It gives back the promise's result if it finishes in time, and rejects with `"Timed out"` if it takes longer.

**Answer:** race the promise against a timer. `Promise.race` settles with whichever finishes first.

```js
function withTimeout(promise, ms) {
  let timer;
  const timeout = new Promise((_, reject) => {
    timer = setTimeout(() => reject(new Error("Timed out")), ms);
  });
  return Promise.race([promise, timeout]).finally(() => clearTimeout(timer));
}
```

- `finally` clears the timer, so it doesn't stay behind after a fast result.
- The slow request is **not cancelled**; only its result is ignored. To really cancel a `fetch`, use `fetch(url, { signal: AbortSignal.timeout(ms) })`.

This uses only Day 6 topics: `new Promise`, `setTimeout` and `Promise.race`.

## 6. Debounce or throttle for reading position

**Question:** save the reading position while the user scrolls, at most once every 2 seconds, and keep saving during the scroll. Debounce or throttle, and why not the other?

**Answer:** **throttle**. It runs at most once every 2 seconds while scroll events keep coming.

Debounce would not work, because every scroll event restarts its timer. Nothing is saved until the user stops, so closing the app mid-scroll loses the position.

- Throttle runs only when events happen. If the user is not scrolling, it does not run. Something that runs every 2 seconds no matter what is `setInterval`.
- In practice, also save once at the end, so the final position is not missed.

## 7. Shared array on a prototype

**Question:** what do the two `console.log` lines print, and why?

```js
function User(name) {
  this.name = name;
}
User.prototype.roles = ["viewer"];

const asha = new User("Asha");
const ravi = new User("Ravi");

asha.roles.push("admin");
console.log(ravi.roles); // ["viewer", "admin"]

asha.roles = ["owner"];
console.log(ravi.roles); // ["viewer", "admin"]
```

**Answer:** both print `["viewer", "admin"]`.

- **Reading looks up the chain.** `asha` has no `roles` of its own, so JavaScript finds the one on `User.prototype`. Both users share that array, and `push` changes it for both.
- **Assigning does not.** `asha.roles = [...]` creates a new `roles` on `asha` only. `ravi` still sees the shared one.

Analogy: a shared lift in a building. If you damage it, everyone is affected. If you build your own, only you use it.

**Fix:** give each object its own array, inside the constructor:

```js
class User {
  constructor(name) {
    this.name = name;
    this.roles = ["viewer"];
  }
}
```

`function User` with `new` is the older way to write a class. The capital letter is only a naming convention. Basics are in the Day 4 note, under Prototypes.

## 8. Paid total per customer

**Question:** from a list of orders like `{ customer: "Asha", amount: 500, status: "PAID" }`, return the total paid amount per customer, highest first, as `[{ customer, total }]`.

**Answer:** keep the paid orders, add them up per customer with `reduce`, sort by total, then turn each pair into an object.

```js
function getPaidTotals(orders) {
  const totals = orders
    .filter((order) => order.status === "PAID")
    .reduce((acc, { customer, amount }) => {
      acc[customer] = (acc[customer] ?? 0) + amount;
      return acc;
    }, {});

  return Object.entries(totals)
    .map(([customer, total]) => ({ customer, total }))
    .sort((a, b) => b.total - a.total);
}
```

- My version used a `for` loop with `push` at the end. `map` does the same in one line.
- `(acc[customer] ?? 0) + amount` replaces the `if / else`.
- Adding up is O(n). Sorting is O(k log k), where k is the number of customers.

## 9. Does `async` stop a page freezing?

**Question:** a loop of heavy calculations freezes the page for 3 seconds. A teammate says, "Just make it `async`, then it won't block the page." Are they right?

**Answer:** no. `async` does not move work to another thread. JavaScript on a page runs on one **main thread**, which also handles clicks, typing and drawing. While the loop runs, nothing else can.

Analogy: one cook in a kitchen. Writing "async" on the order does not add a second cook.

`await` helps with **waiting** (network, timers), because the browser does the waiting. It does not help with **calculating**.

| Fix | Use when |
|---|---|
| **Web Worker** | The work is heavy and doesn't touch the page. It runs on another thread |
| Split into chunks | The work is medium sized |
| Do it on the server | The data is already there |

Splitting into chunks gives the page a turn between groups:

```js
async function buildReport(rows) {
  const report = [];
  for (let i = 0; i < rows.length; i++) {
    if (i > 0 && i % 100 === 0) {
      await new Promise((resolve) => setTimeout(resolve)); // let the page respond
    }
    report.push(heavyCalculation(rows[i]));
  }
  return report;
}
```

`await null` would not work here. It uses the microtask queue, which is emptied before the page gets a turn.

## 10. Popup that slows the page down

Skipped. The question was about finding a memory leak in plain JavaScript. The topic is explained in Mock 1, question 10.

## My mistakes

- **`withTimeout`:** I knew `Promise.race` and `setTimeout` but did not think of joining them.
- **Prototypes:** reading looks up the chain, assigning does not. An array on a prototype is shared by every object.
- **`async` and freezing:** `async` helps with waiting, not with heavy calculation. There is still one main thread.
- **Throttle:** it runs only when events happen. `setInterval` is the one that runs no matter what.
- **Explain the approach first:** I skipped it in question 2 and did it well in question 8.
