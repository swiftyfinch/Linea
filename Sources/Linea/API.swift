/// Solves the equations and returns the value of `name`, or nil if it is not uniquely determined.
public func calculate(_ equations: [String], find name: String) -> Double? {
    calculate(equations, find: [name])[name]
}

/// Solves the equations and returns the uniquely determined values among `names`.
public func calculate(_ equations: [String], find names: [String]) -> [String: Double] {
    do {
        let solution = try LinearSystem(equations).solve()
        return solution.filter { names.contains($0.key) }
    } catch {
        preconditionFailure("\(error)")
    }
}
