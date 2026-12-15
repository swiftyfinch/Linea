# Linea

Tiny Swift library that solves linear equations written as strings.

```swift
import Linea

let x = calculate(["2x + 3 = 11"], find: "x")                           // 4
let results = calculate(["x + y = 10", "x - y = 2"], find: ["x", "y"])  // x = 6, y = 4
```

- Variables that are not uniquely determined are omitted (`nil` for a single name).
- Non-linear expressions (`x * y`) are rejected by `LinearSystem(_:)`.
