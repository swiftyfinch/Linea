/// Solves linear equations written as strings and returns the value of `name`.
///
///     let x = try calculate(["2x + 3 = 11"], find: "x")   // 4
///
/// - Returns: The value, or `nil` if `name` is not uniquely determined by the equations.
/// - Throws: ``LineaError`` if an equation is malformed, non-linear, or the system is inconsistent.
public func calculate(_ equations: [String], find name: String) throws -> Double? {
    try calculate(equations, find: [name])[name]
}

/// Solves linear equations written as strings and returns the values of `names`.
///
///     let values = try calculate(["x + y = 10", "x - y = 2"], find: ["x", "y"])
///     // ["x": 6, "y": 4]
///
/// - Returns: The uniquely determined values among `names`; free variables are omitted.
/// - Throws: ``LineaError`` if an equation is malformed, non-linear, or the system is inconsistent.
public func calculate(_ equations: [String], find names: [String]) throws -> [String: Double] {
    let solution = try LinearSystem(equations).solve()
    return solution.filter { names.contains($0.key) }
}

/// Same as ``calculate(_:find:)-(_,String)`` but returns an integer.
///
///     let x: Int? = try calculate(["2x = 8"], find: "x")   // 4
///
/// - Throws: ``LineaError/notAnInteger(_:)`` if the value is not (nearly) an integer,
///   plus the errors of the `Double` overload.
public func calculate(_ equations: [String], find name: String) throws -> Int? {
    guard let value: Double = try calculate(equations, find: name) else { return nil }
    let rounded = value.rounded()
    guard abs(value - rounded) <= integerTolerance, let integer = Int(exactly: rounded) else {
        throw LineaError.notAnInteger(value)
    }
    return integer
}

private let integerTolerance = 1e-6
