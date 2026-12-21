# Day 2 - if/else and switch

## if / else

```js
const marks = 72;
if (marks >= 90) {
  console.log("A");
} else if (marks >= 60) {
  console.log("B");
} else {
  console.log("C");
}
// B - checks run top to bottom; the first true branch wins
```

Ternary for a simple two-way value: `const label = age >= 18 ? "adult" : "minor";`

Truthy/falsy: `false`, `0`, `""`, `null`, `undefined`, `NaN` are falsy. Everything else is truthy, including `"0"`, `[]` and `{}`.

## switch

Use it when you compare **one value** against many exact matches.

```js
function statusMessage(status) {
  switch (status) {
    case "PENDING":
      return "Waiting for payment";
    case "PAID":
      return "Payment received";
    case "SHIPPED":
      return "On the way";
    default:
      return "Unknown status";
  }
}
statusMessage("PAID");   // "Payment received"
```

- `switch` compares with `===`: `case 1` won't match `"1"`.
- `return` ends the function, so no `break` is needed above.
- `default` runs when nothing matches.

## break and fall-through

Without `break`, execution falls into the next case.

```js
switch (2) {
  case 1: console.log("one");
  case 2: console.log("two");
  case 3: console.log("three");
}
// two
// three   <- fell through
```

Sometimes useful on purpose, to group cases:

```js
switch (day) {
  case "Sat":
  case "Sun":
    console.log("Weekend");
    break;
  default:
    console.log("Weekday");
}
```

## if/else vs switch

- Ranges or different conditions (`marks >= 90`, `age < 18 && hasId`): `if/else`.
- One variable, many exact values: `switch`, or an object lookup: `const msg = { PAID: "Payment received" }[status] ?? "Unknown status";`

## Interview one-liners

- Fall-through: without `break` (or `return`), the next case also runs.
- `switch` uses strict equality (`===`).
