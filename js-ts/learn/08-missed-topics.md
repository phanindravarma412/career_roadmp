# JavaScript topics the plan missed

Interview topics that Days 1-7 did not teach. Do the **Must know** ones first, two a day.

## The full list

| # | Topic | Priority |
|---|---|---|
| 1 | Debounce and throttle | Must know |
| 2 | Type conversion, truthy and falsy | Must know |
| 3 | Event bubbling and delegation | Must know |
| 4 | `fetch` errors and cancelling requests | Must know |
| 5 | Memory leaks | Must know |
| 6 | Write your own `Promise.all` | Must know |
| 7 | Write your own `map` and `bind` | Must know |
| 8 | Limit and retry async calls | Must know |
| 9 | Currying and compose | Should know |
| 10 | Flatten and deep clone by hand | Should know |
| 11 | Event emitter (pub/sub) | Should know |
| 12 | Custom errors and unhandled rejections | Should know |
| 13 | `Object.freeze` and property settings | Should know |
| 14 | Iterators and generators | Should know |
| 15 | `WeakMap` and `Symbol` | Good to know |
| 16 | `Proxy` | Good to know |
| 17 | Page loading and smooth rendering | Good to know |

Debounce was in the plan only as a React search task (Week 1). Throttle was not there at all.

## 1. Debounce and throttle

Both stop a function from running too often.

- **Debounce:** wait until the events **stop**, then run once. A lift door: each new person restarts the wait.
- **Throttle:** run at most once per wait time **while** events continue. A bus: it leaves every 10 minutes, however many people arrive.

| | Debounce | Throttle |
|---|---|---|
| Use for | Search box, autosave | Scroll, mouse move, drag |
| Events for 10 s, wait 2 s | Runs once, after they stop | Runs about 5 times |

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
    if (now - last < wait) return; // too soon, skip
    last = now;
    fn.apply(this, args);
  };
}
```

**Say this:** "Debounce runs after the user stops. Throttle runs at a steady rate while they continue."

## 2. Type conversion, truthy and falsy

**Falsy values:** `false`, `0`, `-0`, `0n`, `""`, `null`, `undefined`, `NaN`. Everything else is truthy, including `[]`, `{}` and `"0"`.

| Code | Result | Why |
|---|---|---|
| `1 + "2"` | `"12"` | `+` with a string joins |
| `"6" / "2"` | `3` | Other maths operators convert to numbers |
| `[] + []` | `""` | Arrays become strings first |
| `[] == false` | `true` | Both become `0` |
| `null == undefined` | `true` | Special rule |
| `null == 0` | `false` | `null` loosely equals only `undefined` |
| `NaN === NaN` | `false` | Use `Number.isNaN(x)` |
| `0.1 + 0.2 === 0.3` | `false` | Decimals are stored approximately |

A common React bug: `{items.length && <List />}` shows a `0` on screen when the list is empty. Use `items.length > 0 &&`.

**Say this:** "I use `===`, so I don't depend on conversion rules."

## 3. Event bubbling and delegation

A click travels down from `document` to the target (**capturing**), then back up through its parents (**bubbling**). Listeners run while bubbling by default.

**Delegation:** put one listener on the parent instead of one on each child. Like one receptionist for the building instead of one at every desk.

```js
document.querySelector("#list").addEventListener("click", (event) => {
  const item = event.target.closest("li");
  if (!item) return;
  console.log(item.dataset.id);
});
```

It uses fewer listeners, and it works for items added later.

| Code | Meaning |
|---|---|
| `event.target` | The element that was clicked |
| `event.currentTarget` | The element that has the listener |
| `event.stopPropagation()` | Stop the event reaching other elements |
| `event.preventDefault()` | Stop the browser's own action, such as submitting a form |

**Say this:** "Delegation works because events bubble up to the parent."

## 4. `fetch` errors and cancelling requests

**The trap:** `fetch` does not reject on 404 or 500. It rejects only when there is no usable response, such as a network failure or a cancelled request. Check `response.ok` yourself.

```js
async function getUser(id, signal) {
  const response = await fetch(`/api/users/${id}`, { signal });
  if (!response.ok) throw new Error(`HTTP ${response.status}`);
  return response.json();
}
```

**Race condition:** the user types "re", then "react". If the "re" response arrives last, it replaces the right results. Cancel the old request:

```js
let controller;

async function search(text) {
  controller?.abort(); // cancel the previous request
  controller = new AbortController();
  try {
    const url = `/api/search?q=${encodeURIComponent(text)}`;
    const response = await fetch(url, { signal: controller.signal });
    return await response.json();
  } catch (error) {
    if (error.name === "AbortError") return; // we cancelled it
    throw error;
  }
}
```

**Say this:** "Debounce reduces the number of requests. `AbortController` stops an old response from winning."

## 5. Memory leaks

JavaScript frees an object when nothing reachable points to it. A leak is something you no longer need that is still being held. A hotel guest who left without checking out: the room stays blocked.

| Cause | Fix |
|---|---|
| Timer never cleared | `clearInterval(id)` |
| Listener on `window` never removed | `removeEventListener` with the same function |
| WebSocket or subscription left open | Close it |
| Cache that only grows | Limit its size |
| Variable holding a removed DOM element | Set it to `null` |

```js
useEffect(() => {
  const id = setInterval(refresh, 5000);
  return () => clearInterval(id); // cleanup
}, []);
```

**To find one:** Chrome DevTools, Memory tab. Take a snapshot, repeat the action several times, take another, then compare what keeps growing.

**Say this:** "I check the cleanup of timers, listeners and subscriptions first."

## 6. Write your own `Promise.all`

```js
function promiseAll(items) {
  return new Promise((resolve, reject) => {
    const results = [];
    let done = 0;
    if (items.length === 0) return resolve(results);

    items.forEach((item, index) => {
      Promise.resolve(item).then((value) => {
        results[index] = value; // keep input order
        done++;
        if (done === items.length) resolve(results);
      }, reject);
    });
  });
}
```

What interviewers check:

1. Results are in input order, so write by `index`, not `push`.
2. Count finished items. `results.length` is wrong when a later one finishes first.
3. An empty array resolves straight away.
4. Plain values work too, because of `Promise.resolve`.

## 7. Write your own `map` and `bind`

A **polyfill** is your own version of a built-in, for places that don't have it.

```js
Array.prototype.myMap = function (callback, thisArg) {
  const result = new Array(this.length);
  for (let i = 0; i < this.length; i++) {
    if (i in this) result[i] = callback.call(thisArg, this[i], i, this);
  }
  return result;
};

Function.prototype.myBind = function (context, ...first) {
  const fn = this;
  return function (...rest) {
    return fn.apply(context, [...first, ...rest]);
  };
};

console.log([1, 2, 3].myMap((n) => n * 2)); // [2, 4, 6]
```

Use a normal `function`, not an arrow: inside it, `this` is the array or function it was called on.

Do this only for interviews. In real code, don't add to built-in prototypes. Also practise `filter` and `reduce` this way.

## 8. Limit and retry async calls

`runWithLimit` is in Mock 1, question 3. The other common one is **retry with backoff**: wait longer after each failure, so a struggling server gets time to recover.

```js
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

async function retry(fn, times = 3, delay = 500) {
  for (let attempt = 1; attempt <= times; attempt++) {
    try {
      return await fn(); // await is needed, or catch misses the error
    } catch (error) {
      if (attempt === times) throw error;
      await sleep(delay * 2 ** (attempt - 1)); // 500, then 1000
    }
  }
}
```

Don't retry errors that can't fix themselves, such as 400 or 401. Be careful with payments: retrying can charge twice.

## 9. Currying and compose

**Currying:** turn `f(a, b, c)` into `f(a)(b)(c)`, so you can fill in some values now and the rest later.

```js
function curry(fn) {
  return function curried(...args) {
    if (args.length >= fn.length) return fn(...args);
    return (...more) => curried(...args, ...more);
  };
}

const add = curry((a, b, c) => a + b + c);
console.log(add(1)(2)(3)); // 6
console.log(add(1, 2)(3)); // 6
```

`fn.length` is the number of parameters the function declares. The curried function remembers earlier values through a closure.

**Compose and pipe:** join small functions into one. `pipe` runs left to right, `compose` runs right to left.

```js
const pipe = (...fns) => (value) => fns.reduce((acc, fn) => fn(acc), value);

const slug = pipe((s) => s.trim(), (s) => s.toLowerCase(), (s) => s.replaceAll(" ", "-"));
console.log(slug(" Hello World ")); // hello-world
```

## 10. Flatten and deep clone by hand

Both use **recursion**: the function calls itself for each nested level.

```js
function flatten(list) {
  return list.reduce(
    (out, item) => out.concat(Array.isArray(item) ? flatten(item) : [item]),
    []
  );
}
console.log(flatten([1, [2, [3, [4]]]])); // [1, 2, 3, 4]

function deepClone(value) {
  if (value === null || typeof value !== "object") return value;
  if (Array.isArray(value)) return value.map(deepClone);
  return Object.fromEntries(
    Object.entries(value).map(([key, v]) => [key, deepClone(v)])
  );
}
```

This clone handles plain objects and arrays only. It breaks on `Date`, `Map` and objects that point to themselves. In real code use `list.flat(Infinity)` and `structuredClone(value)`.

`JSON.parse(JSON.stringify(x))` drops `undefined` and functions, and turns a `Date` into a string.

## 11. Event emitter (pub/sub)

One part announces, others listen, and neither knows the other. Like a YouTube channel and its subscribers.

```js
class Emitter {
  #handlers = new Map();

  on(name, fn) {
    if (!this.#handlers.has(name)) this.#handlers.set(name, new Set());
    this.#handlers.get(name).add(fn);
    return () => this.off(name, fn); // call this to unsubscribe
  }
  off(name, fn) {
    this.#handlers.get(name)?.delete(fn);
  }
  emit(name, ...args) {
    for (const fn of [...(this.#handlers.get(name) ?? [])]) fn(...args);
  }
}

const bus = new Emitter();
const stop = bus.on("paid", (id) => console.log(`Order ${id}`));
bus.emit("paid", 7); // Order 7
stop();
bus.emit("paid", 8); // prints nothing
```

A common follow-up is `once`: subscribe, then unsubscribe after the first call.

## 12. Custom errors and unhandled rejections

```js
class ApiError extends Error {
  constructor(message, status, options) {
    super(message, options);
    this.name = "ApiError";
    this.status = status;
  }
}

try {
  throw new ApiError("Not found", 404);
} catch (error) {
  if (error instanceof ApiError) console.log(error.status); // 404
  else throw error; // not ours, so pass it on
}
```

- Keep the original error: `new Error("Could not load user", { cause: error })`.
- A rejected promise that nobody catches is an **unhandled rejection**. In Node it stops the program by default.
- In the browser, log them with `window.addEventListener("unhandledrejection", ...)`.
- `try/catch` cannot catch an error thrown later inside a `setTimeout` callback. The `try` has already finished.

## 13. `Object.freeze` and property settings

| | Add | Delete | Change |
|---|---|---|---|
| `const obj` | Yes | Yes | Yes |
| `Object.seal(obj)` | No | No | Yes |
| `Object.freeze(obj)` | No | No | No |

`freeze` is **shallow**: nested objects can still change.

```js
const config = Object.freeze({ url: "/api", retry: { times: 3 } });
config.retry.times = 5;
console.log(config.retry.times); // 5
```

Changing a frozen property throws in strict mode and is ignored otherwise.

Every property also has settings, set with `Object.defineProperty`: `writable` (can change), `enumerable` (shows in loops and `Object.keys`), `configurable` (can be deleted or redefined). With `defineProperty` they all start as `false`.

## 14. Iterators and generators

`for...of` and spread work on anything **iterable**: arrays, strings, `Map`, `Set`. Plain objects are not iterable, so use `Object.entries(obj)`.

A **generator** (`function*`) pauses at each `yield` and continues when asked. A ticket machine: one number per press.

```js
function* ids() {
  let id = 1;
  while (true) yield id++;
}
const gen = ids();
console.log(gen.next().value); // 1
console.log(gen.next().value); // 2
```

Make your own object work with `for...of`:

```js
const range = {
  from: 1,
  to: 3,
  *[Symbol.iterator]() {
    for (let n = this.from; n <= this.to; n++) yield n;
  },
};
console.log([...range]); // [1, 2, 3]
```

Useful for loading page by page. For async data, use `async function*` with `for await...of`.

## 15. `WeakMap` and `Symbol`

**`WeakMap`:** the keys are objects, and an entry does not keep its key alive. When nothing else uses the object, the entry can be removed from memory.

| | `Map` | `WeakMap` |
|---|---|---|
| Keys | Anything | Objects (and some symbols) |
| Keeps keys alive | Yes | No |
| Loop or `size` | Yes | No |

Use it to attach data to a DOM element or object without causing a leak.

**`Symbol`:** a value that is always unique, so it never clashes with another key.

```js
const id = Symbol("id");
const user = { name: "Ravi", [id]: 7 };
console.log(user[id]);                     // 7
console.log(Object.keys(user));            // ["name"]
console.log(Symbol("id") === Symbol("id")); // false
```

## 16. `Proxy`

A wrapper that can step in when an object is read or changed. Like a security guard at the door.

```js
const user = new Proxy({ age: 30 }, {
  set(target, key, value) {
    if (key === "age" && value < 0) throw new RangeError("Age must be positive");
    return Reflect.set(target, key, value);
  },
});
user.age = 31;
console.log(user.age); // 31
```

Vue 3 and MobX use it to notice changes. For interviews, knowing what it does and one use is enough.

## 17. Page loading and smooth rendering

| Script tag | Download | Runs |
|---|---|---|
| `<script>` | Stops page parsing | Straight away |
| `<script async>` | In parallel | When ready, in any order |
| `<script defer>` | In parallel | After parsing, in page order |

`type="module"` scripts are deferred by default.

- **Reflow:** the browser recalculates sizes and positions. Expensive.
- **Repaint:** it redraws, for example after a colour change. Cheaper.
- **Layout thrashing:** reading a size and writing a style again and again in a loop. Do all the reads first, then all the writes.
- For animation, change `transform` and `opacity`, which usually avoid reflow. In JavaScript, use `requestAnimationFrame`, which runs before the next repaint.
- Long calculations freeze the page. Split them up, or move them to a **Web Worker**, which runs on another thread but can't touch the DOM.

## Already in the plan for later

You haven't missed these; they come in later weeks: CORS, cookies vs `localStorage`, XSS and CSRF, code splitting, worker threads, and more event loop and closure practice.

## Things to remember

- **Debounce or throttle?** Debounce waits for a stop; throttle keeps a steady rate.
- **Does `fetch` reject on 404?** No, check `response.ok`.
- **Why does delegation work?** Events bubble up.
- **Why write by index in `Promise.all`?** Results must keep input order.
- **Is `Object.freeze` deep?** No, only the top level.
- **`defer` or `async`?** `defer` keeps the order and waits for the page to be parsed.
