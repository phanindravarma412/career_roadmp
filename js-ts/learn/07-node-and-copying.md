# Day 7 - Node basics, copying, safe access

## npm and package.json

`package.json` is a recipe card: ingredients (packages) and steps (scripts). `npm` is the cook.

| Term | Meaning |
|---|---|
| `dependencies` | Needed when the app runs in production (`express`) |
| `devDependencies` | Needed only while coding (`typescript`, `tsx`) |
| `scripts` | Short names for commands: `npm run check` runs `tsc --noEmit` |
| `node_modules` | Downloaded packages. Never commit; `npm install` recreates it |
| `package-lock.json` | Exact installed versions. Always commit |

- `npm install x` adds to `dependencies`; `npm install -D x` adds to `devDependencies`.
- The section matters: `npm install --omit=dev` skips `devDependencies`, so `express` there would crash production.
- `tsx: command not found` after cloning means `npm install` was not run.
- For Node types, install `@types/node` and set `"types": ["node"]` in `tsconfig.json`.

## process, path, fs

A courier: `process` knows where you are, `path` writes the address, `fs` opens the door.

```ts
import fs from "node:fs";
import path from "node:path";

const name = process.argv[2] ?? "Guest";           // first word after the file name
const file = path.join(process.cwd(), "note.txt"); // folder you ran the command from
fs.writeFileSync(file, `Hello ${name}`);           // creates the file, or replaces its text
console.log(fs.readFileSync(file, "utf8"));        // Hello Guest
```

- Without `"utf8"`, `readFileSync` returns a `Buffer` (raw bytes), not text.
- `writeFileSync` replaces; `appendFileSync` adds to the end.
- `process.env.PORT` is a string or `undefined`, never a number.
- `Sync` blocks everything until the file is ready. Fine in a script; in a server use `fs/promises` with `await`.

**JSON files:** a file holds text, so read, then parse; stringify, then write.

```ts
const text = JSON.stringify([{ city: "Pune" }], null, 2); // object -> text
const list: { city: string }[] = JSON.parse(text);        // text -> object
console.log(list[0]?.city);                               // Pune
```

`JSON.parse` returns `any`, so TypeScript trusts the type you write without checking the data. It throws a `SyntaxError` on invalid JSON.

## Copying objects

| Code | What you get |
|---|---|
| `b = a` | No copy: two names for one object |
| `{ ...a }` or `Object.assign({}, a)` | Shallow: top level copied, nested objects shared |
| `structuredClone(a)` | Deep: nested objects copied too (throws if there is a function inside) |

```ts
const user = { name: "Ravi", address: { city: "Hyderabad" } };
const shallow = { ...user };
const deep = structuredClone(user);
shallow.name = "Sita";
shallow.address.city = "Pune";
console.log(user.name);            // Ravi - top level is separate
console.log(user.address.city);    // Pune - nested object is shared
console.log(deep.address.city);    // Hyderabad
```

Analogy: a shallow copy is a new keyring with the same house keys. Both open the same house.

## Safe access: `?.` and `??`

| Code | Result |
|---|---|
| `user?.address?.city` | `undefined` if `user` or `address` is `null`/`undefined`, instead of a crash |
| `0 ?? 5` | `0` - falls back only on `null`/`undefined` |
| `0 \|\| 5` | `5` - falls back on any falsy value (`0`, `""`, `false`, `NaN`) |

Use `??` for defaults when `0` or `""` is a valid value, e.g. `quantity ?? 1`.

## Day 3 again, in TypeScript

- `Map<string, number>` for word count, `Record<string, string[]>` for groups.
- `reduce` with an empty start needs the type: `reduce<Record<string, string[]>>(..., {})`.
- With `noUncheckedIndexedAccess`, `arr[i]` and `text[0]` may be `undefined`. Check first, or use `for...of`, which gives the value directly. `!` only silences the error.

## 3 lines to remember

1. `dependencies` run in production, `devDependencies` only while coding.
2. Spread copies one level; `structuredClone` copies everything.
3. `??` keeps `0` and `""`; `||` throws them away.
