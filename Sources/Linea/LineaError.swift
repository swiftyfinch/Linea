public enum LineaError: Error, Equatable, CustomStringConvertible {
    /// An equation could not be parsed.
    case syntax(String)
    /// An equation is valid but not linear, e.g. a product of two variables.
    case nonLinear(String)
    /// The equations contradict each other, e.g. `x = 1` and `x = 2`.
    case inconsistent
    /// An integer was requested, but the solution is not an integer.
    case notAnInteger(Double)

    public var description: String {
        switch self {
        case .syntax(let message): return "Syntax error: \(message)"
        case .nonLinear(let message): return "Non-linear expression: \(message)"
        case .inconsistent: return "The equations contradict each other"
        case .notAnInteger(let value): return "Expected an integer, got \(value)"
        }
    }
}
