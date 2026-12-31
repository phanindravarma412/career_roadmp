# Mock 1 - JavaScript

Started 2026-12-31. 10 questions. Cover the answer, say yours out loud, then compare.

| # | Question | Result |
|---|---|---|
| 1 | `this` in four kinds of call | Correct output, loose reasons |
| 2 | Same call in a non-module script | Correct |
| 3 | `runWithLimit(tasks, limit)` | Working code |
| 4 | What happens when one task fails | Not answered |
| 5 | Debounce vs throttle | Throttle: revise |
| 6 | Spread copy of a nested object | Correct |
| 7 | Event loop output order | Correct |
| 8 | `forEach` with `async` | Correct cause, slow fix |
| 9 | Make `getTotal` faster | To answer |
| 10 | Coming next | - |

## 1. What does `this` point to?

**Question:** in an ES module, what does each line print?

```js
const user = {
  name: "Asha",
  regular() { return this.name; },
  arrow: () => { return this?.name; },
  delayed() { return [1].map(() => this.name)[0]; },
};
const { regular } = user;

console.log(user.regular()); // Asha
console.log(user.arrow());   // undefined
console.log(user.delayed()); // Asha
console.log(regular());      // TypeError
```

**Answer:** look at how the function is called, not where it is stored.

- `user.regular()`: called with `user.` in front, so `this` is `user`.
- `user.arrow()`: an arrow has no `this` of its own. It uses the one outside the object, which is `undefined` at the top of a module. `?.` then gives `undefined` instead of an error.
- `user.delayed()`: `this` is `user` because of the call, and the inner arrow uses that same `this`.
- `regular()`: nothing in front. Modules are always strict, so `this` is `undefined`, and reading `undefined.name` throws.

## 2. The same `regular()` in a plain script

**Question:** what does `regular()` return with a plain `<script>` tag and no `"use strict"`?

**Answer:** an empty string. In non-strict code a plain call sets `this` to `window`, and `window.name` is a built-in property that starts as `""`.

| Code | `this` in a plain call | `regular()` |
|---|---|---|
| Module or strict | `undefined` | Throws `TypeError` |
| Non-strict script | `window` | `""` |

## 3. Run promises with a limit

**Question:** write `runWithLimit(tasks, limit)`. Never run more than `limit` at once, start the next task as soon as one finishes, keep results in input order, and reject if any task rejects.

**Answer:** start `limit` workers. Each one takes the next task when it is free, like counters at a bank sharing one queue.

```js
async function runWithLimit(tasks, limit) {
  if (!Number.isInteger(limit) || limit <= 0) {
    throw new Error("Limit must be a positive integer");
  }
  const results = [];
  let nextIndex = 0;

  async function worker() {
    while (nextIndex < tasks.length) {
      const currentIndex = nextIndex++;
      results[currentIndex] = await tasks[currentIndex]();
    }
  }

  await Promise.all(Array.from({ length: limit }, worker));
  return results;
}
```

- All tasks run. The limit only controls how many run **at the same time**.
- It is not batches: one slow task does not hold up the other slots.
- `results[currentIndex]` keeps the input order, whichever finishes first.
- Two workers never take the same task: there is no `await` between reading `nextIndex` and increasing it.

## 4. What if one task fails?

**Question:** 200 tasks, limit 5, and the third rejects after 100 ms. What happens?

**Answer:**

- **The caller** gets the rejection straight away, because `Promise.all` rejects on the first failure.
- **The other uploads keep going.** Only the worker that failed stops. The other four keep taking tasks, and their results are thrown away.

To stop new tasks from starting, share a flag:

```js
let failed = false;

async function worker() {
  while (!failed && nextIndex < tasks.length) {
    const currentIndex = nextIndex++;
    try {
      results[currentIndex] = await tasks[currentIndex]();
    } catch (error) {
      failed = true;
      throw error; // the caller still gets the rejection
    }
  }
}
```

Tasks already running still finish. To cancel those too, use `AbortController`.

## 5. Debounce vs throttle

**Question:** what is the difference, and where would you use each?

**Answer:** debounce is a lift door: each new person restarts the wait. Throttle is a bus: it leaves every 10 minutes, however many people arrive.

| | Debounce | Throttle |
|---|---|---|
| Runs | Once, after the events **stop** for the wait time | At most once per wait time, **while** events continue |
| Use for | Search box, autosave, form validation | Scroll position, mouse move, drag |
| Scroll for 10 s, wait 2 s | Once, 2 s after scrolling stops | About 5 times, during the scroll |

```js
function debounce(fn, wait) {
  let timer;
  return function (...args) {
    clearTimeout(timer); // every call restarts the wait
    timer = setTimeout(() => fn.apply(this, args), wait);
  };
}

function throttle(fn, wait) {
  let last = -Infinity;
  return function (...args) {
    const now = Date.now();
    if (now - last < wait) return; // too soon, skip this call
    last = now;
    fn.apply(this, args);
  };
}
```

This simple throttle drops the final call if it comes too soon. Library versions such as Lodash also run once at the end.

## 6. Copying with spread

**Question:** what does this print?

```js
const original = { name: "Phone", specs: { ram: 8 } };
const copy = { ...original };
copy.name = "Tablet";
copy.specs.ram = 16;

console.log(original.name);      // Phone
console.log(original.specs.ram); // 16
```

**Answer:** spread makes a **shallow** copy. `name` is copied, but `specs` is the same object in both. For a full copy, use `structuredClone(original)`.

## 7. Event loop order

**Question:** in what order do these print?

```js
console.log("1");
setTimeout(() => console.log("2"), 0);
Promise.resolve()
  .then(() => console.log("3"))
  .then(() => console.log("4"));
(async () => {
  console.log("5");
  await null;
  console.log("6");
})();
console.log("7");
```

**Answer:** `1 5 7 3 6 4 2`

1. Normal code first: `1`, `5`, `7`. An `async` function runs normally until its first `await`.
2. Then microtasks, in the order they were queued: `3`, `6`. The second `.then` is queued only after `3` has run, so `4` comes after `6`.
3. Then the `setTimeout`: `2`.

## 8. Why is the total always 0?

**Question:** `fetchPrice` works, so why does this always return `0`?

```js
async function getTotal(ids) {
  let total = 0;
  ids.forEach(async (id) => {
    const price = await fetchPrice(id);
    total += price;
  });
  return total;
}
```

**Answer:** `forEach` ignores the promises its callback returns. `return total` runs before any price has arrived. A `for...of` loop waits for each one, so the total is correct:

```js
for (const id of ids) {
  total += await fetchPrice(id);
}
```

The code after `await` does not join the microtask queue straight away. It joins only when the `fetchPrice` promise settles.

## 9. Make it faster (to answer)

**Question:** there are 50 ids and each `fetchPrice` takes about 200 ms. Roughly how long does the `for...of` version take, and how would you make it faster? The prices don't depend on each other.

**Answer:** not answered yet. This gets filled in after I try it.

## My mistakes

- **Throttle:** I described it as a delay before the call. That is debounce. Throttle keeps running during the events, at most once per wait time.
- **`runWithLimit`, second version:** my `try/catch` swallowed the error, so the promise never rejected, and a failed task looked like a normal result.
- **`this`:** I said "there is no name in the lexical scope". `this.name` is not a variable lookup; first say what `this` is.
- **Read the full question:** I missed "talk me through it" and "the prices don't depend on each other".
