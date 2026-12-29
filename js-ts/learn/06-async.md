# Day 6 - Promises, async/await, event loop

## Promises

A promise is a value that arrives later. Three states: **pending** -> **fulfilled** or **rejected**. Once settled, it never changes again.

Analogy: a food-court buzzer. You hold it now; the food (or "sorry, sold out") comes later.

```js
function fetchUsers() {
  return new Promise((resolve, reject) => {
    setTimeout(() => {
      if (Math.random() >= 0.5) resolve([{ id: 1, name: "Ravi" }]);
      else reject(new Error("Network error"));
    }, 1000);
  });
}
```

- `resolve(value)` -> `.then` / `await` gets the value. `reject(error)` -> `.catch` / `catch` gets the error.
- The function given to `new Promise` runs **immediately**. The waiting comes from `setTimeout`, not from the promise.

## async / await

```js
async function main() {
  try {
    const users = await fetchUsers();
    console.log(users);
  } catch (error) {
    console.log(`Failed: ${error.message}`);   // the program does not crash
  } finally {
    console.log("Done");                       // runs either way
  }
}
```

- `await` pauses only its own `async` function, not the whole program.
- An `async` function always returns a promise.
- Without `await`, `try/catch` misses the rejection.

## Event loop

```js
console.log(1);
setTimeout(() => console.log(2));
Promise.resolve().then(() => console.log(3));
console.log(4);
// 1 4 3 2
```

| Order | What runs | Here |
|---|---|---|
| 1 | Normal code (call stack) | `1`, `4` |
| 2 | **All** microtasks (promises) | `3` |
| 3 | One macrotask (`setTimeout`), then step 2 again | `2` |

`setTimeout(fn, 0)` means "after the current code and all waiting promises", not "now".

## Running several promises

| Method | Gives you | If one fails |
|---|---|---|
| `Promise.all` | All values, in input order | Rejects at once with that error |
| `Promise.allSettled` | `{ status, value }` or `{ status, reason }` for each | Never rejects |
| `Promise.race` | The first to settle | Rejects if the first to settle failed |
| `Promise.any` | The first to succeed | Rejects only if all fail (`AggregateError`) |

- Three calls of 1, 2 and 3 seconds started together take about **3 seconds**, not 6.
- They run together because the calls were **started** before the `await`. `await a(); await b();` runs them one after the other.
- When `Promise.all` rejects, the other calls still keep running; only their results are ignored.

## My mistakes (Day 6)

- `22_fetch_users.js`: the 1-second wait is missing. `1000` was passed to `new Promise(...)`, which ignores it. It must go to `setTimeout`.

## Interview one-liners

- **Microtask vs macrotask?** Promise callbacks are microtasks; all of them run before the next `setTimeout` callback.
- **`all` vs `allSettled`?** `all` when you need every result; `allSettled` when some may fail and you still want the rest.
- **Does `await` block JavaScript?** No, only the `async` function it is in.
