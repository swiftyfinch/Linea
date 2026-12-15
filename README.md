# Linea

Tiny Swift library that solves linear equations written as strings.

```swift
import Linea

let x = try calculate(["2x + 3 = 11"], find: "x")                           // 4
let results = try calculate(["x + y = 10", "x - y = 2"], find: ["x", "y"])  // x = 6, y = 4
```

## Behavior

- Equations support `+ - * /`, parentheses, unary signs and implicit multiplication after a number (`2x`, `3(x + 1)`).
- Variables that are not uniquely determined are omitted (`nil` for a single name).
- `calculate` throws `LineaError`: `.syntax`, `.nonLinear` (e.g. `x * y`) or `.inconsistent` (e.g. `x = 1` and `x = 2`).
- Values are `Double`, so round results when you need integers.
