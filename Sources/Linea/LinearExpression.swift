/// A linear expression: sum(coefficient * variable) + constant.
struct LinearExpression {
    var coefficients: [String: Double] = [:]
    var constant: Double = 0

    var isConstant: Bool { coefficients.isEmpty }

    static func + (lhs: LinearExpression, rhs: LinearExpression) -> LinearExpression {
        var result = lhs
        for (variable, coefficient) in rhs.coefficients {
            result.coefficients[variable, default: 0] += coefficient
        }
        result.constant += rhs.constant
        return result
    }

    static func - (lhs: LinearExpression, rhs: LinearExpression) -> LinearExpression {
        lhs + rhs.scaled(by: -1)
    }

    func scaled(by factor: Double) -> LinearExpression {
        LinearExpression(
            coefficients: coefficients.mapValues { $0 * factor },
            constant: constant * factor
        )
    }
}
