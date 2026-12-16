# ❎ Linea

Tiny Swift library that solves linear equations written as strings.

```swift
import Linea

// 4
let x: Int? = try calculate(["2x + 3 = 11"], find: "x")

// ["x": 6.0, "y": 4.0]
let results: [String: Double] = try calculate(
    [
        "x + y = 10",
        "x - y = 2"
    ],
    find: ["x", "y"]
)
```

## Installation

Add Linea to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/swiftyfinch/Linea.git", from: "0.1.2")
]
```

Then add the product to your target:

```swift
.target(
    name: "MyTarget",
    dependencies: [
        .product(name: "Linea", package: "Linea")
    ]
)
```

In Xcode: File → Add Package Dependencies… and paste the repository URL. \
Requires Swift 6.0 or later.

## Syntax

Linear equations with `+ - * /`, parentheses and unary signs. \
A number may be written right before a variable or parenthesis (implicit multiplication); \
`2 3` or `2a b` are rejected.

All of these are valid:

```swift
"2x + 3 = 11"
"3(x + 1) = y"
"-(a - b) / 2 = c"
```

## Results

Values are `Double` by default. To get an integer, annotate the result type as in the first example. \
Variables that cannot be determined from the equations are omitted (`nil` for a single name).

## Reusing a system

To solve once and query several variables, use `LinearSystem`:

```swift
let solution = try LinearSystem(equations).solve()
let shovel = solution["SHOVEL"]
let x = solution["X"]
```

## Errors

`calculate` throws `LineaError`:

| Case            | When                                          |
|-----------------|-----------------------------------------------|
| `.syntax`       | an equation cannot be parsed                  |
| `.nonLinear`    | variables are multiplied, e.g. `x * y = 4`    |
| `.inconsistent` | equations contradict, e.g. `x = 1`, `x = 2`   |
| `.notAnInteger` | `Int` requested, but the value is fractional  |

## How it works

All equations are solved together as one linear system using Gauss–Jordan elimination on `Double`. \
A variable is returned only if it is uniquely determined.

Limitations:

- Floating-point arithmetic, not exact rationals: results carry small rounding error.
- Dense matrix, O(n³): fine for hundreds of variables, not for thousands.
- Linear equations only.

---

Inspired by [Advent of Code 2026, Day 7 (Part 2)](https://adventofcode.com/2026/day/7).
