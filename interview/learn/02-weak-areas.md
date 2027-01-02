# My weak areas after Mock 1 and 2

Written 2027-01-02, from 20 mock questions plus the Day 4-6 check-ins. Update it after every mock.

## Where I stand

| Skill | Level | Proof |
|---|---|---|
| Arrays, objects, `reduce` | Strong | `getPaidTotals` and `flattenObject` both correct |
| Event loop output order | Strong | Right in Mock 1, including the chained `.then` |
| Async basics | Strong | `forEach` with `async`, `return` without `await` |
| Joining promises together | Medium | Wrote `runWithLimit`, but not `withTimeout` |
| `this` | Medium | Right outputs, loose reasons |
| Prototypes | Weak | Knew the theory on Day 4, could not use it in Mock 2 |
| Memory leaks | Weak | No answer in Mock 1, skipped in Mock 2 |
| One thread and page freezing | Weak | No answer in Mock 2 |

**The pattern:** I am good at writing code and predicting output. I struggle when asked **why** something happens inside JavaScript, or how to find a problem in a running app.

## Priority 1: one thread and page freezing

**Gap:** I can order event loop output, but could not say why `async` does not stop a page freezing.

**Know this:**

- A page has one main thread. It runs JavaScript and also handles clicks, typing and drawing.
- `await` helps with waiting, not with calculating.
- Fixes: a Web Worker, splitting the work into chunks, or doing it on the server.

**I'm ready when:** I can explain in one minute why `async` does not fix a heavy loop, and name two fixes.

Read: Mock 2, question 9.

## Priority 2: memory leaks

**Gap:** this came up in both mocks, and I did not answer it in either. Long-running React and React Native apps have the same problem, so it will come back.

**Know this:**

- Memory is freed only when nothing reachable points to the object.
- Check first: timers, listeners, subscriptions, caches that only grow.
- To find one: take two heap snapshots in Chrome DevTools and compare.

**I'm ready when:** I can name four causes with their fixes, and the snapshot steps.

Read: Mock 1, question 10.

## Priority 3: prototypes in practice

**Gap:** I scored 5 out of 5 on the prototype chain on Day 4, then said "I don't know" in Mock 2. I remember the definition but did not apply it.

**Know this:**

- Reading `obj.x` looks on the object first, then up the chain.
- Assigning `obj.x = ...` normally creates it on the object itself.
- So an array on a prototype is shared by every object.

**I'm ready when:** I can solve Mock 2, question 7 without looking, and explain both lines.

## Priority 4: joining promises

**Gap:** I knew `Promise.race`, `setTimeout` and `new Promise`, but did not think of using them together.

**Practise writing these from memory:**

1. `withTimeout(promise, ms)`: Mock 2, question 5
2. `promiseAll(items)`: missed topics, number 6
3. `retry(fn, times)`: missed topics, number 8

Also remember what happens on failure. When one task in `Promise.all` fails, the others **keep running**. I did not answer that in Mock 1, question 4.

## Priority 5: saying exactly why

**Gap:** the output is right, but the reason is loose.

| I said | Better |
|---|---|
| "There is no name in the lexical scope" | "`this` is `undefined` there, because arrows use the outer `this`" |
| "It runs as a synchronous function" | "It returns the rejected promise before `catch` can see it" |
| "Throttle runs whether he scrolls or not" | "Throttle runs only when events happen" |
| "The key will be object" | "The key is the string `[object Object]`" |

Pattern for any `this` question: first say what `this` **is**, then what it prints.

## How I answer

- **I give up too early.** I said "I don't know" to four questions. For most of them I had already studied some of the pieces. Start with what I do know: "I haven't done this exactly, but I would start with..."
- **I called questions unimportant.** In a real interview that sounds like avoiding them. Say "I haven't worked with that directly", then try.
- **I skip part of the question.** I missed the times in Mock 1, question 9, and the approach in Mock 2, question 2. Before finishing, read the question again.
- **Explaining first works.** Question 8 in Mock 2 was my clearest answer, because I explained each step.

## One week plan

About 20 minutes a day, separate from the daily plan.

| Day | Do this |
|---|---|
| 1 | Page freezing: read, then explain it out loud |
| 2 | Memory leaks: causes, fixes, snapshot steps |
| 3 | Prototypes: redo Mock 2, question 7 |
| 4 | Write `withTimeout` and `promiseAll` from memory |
| 5 | `this`: redo Mock 1, questions 1 and 2, with exact reasons |
| 6 | Two coding questions from the coding list, explained out loud |
| 7 | Take Mock 3 |

## Things to remember

- **Does `async` stop freezing?** No, there is still one main thread.
- **First check for a memory leak?** Timers, listeners and subscriptions that were never cleaned up.
- **Array on a prototype?** Shared by every object.
- **Stuck on a question?** Say what you know and start from there.
