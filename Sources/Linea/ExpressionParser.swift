/// Parses "lhs = rhs" into `lhs - rhs`, which must equal zero.
func parseEquation(_ line: String) throws -> LinearExpression {
    let tokens = try tokenize(line)
    guard let equalsIndex = tokens.firstIndex(of: .symbol("=")),
          tokens.lastIndex(of: .symbol("=")) == equalsIndex else {
        throw LineaError.syntax("expected exactly one '=' in '\(line)'")
    }

    var leftParser = ExpressionParser(tokens: Array(tokens[..<equalsIndex]))
    var rightParser = ExpressionParser(tokens: Array(tokens[(equalsIndex + 1)...]))
    let left = try leftParser.parseExpression()
    let right = try rightParser.parseExpression()
    guard leftParser.isAtEnd, rightParser.isAtEnd else {
        throw LineaError.syntax("unexpected tokens in '\(line)'")
    }
    return left - right
}

/// Recursive descent parser. Supports + - * /, parentheses and unary signs.
/// Implicit multiplication is allowed only after a number ("2x", "3(x + 1)").
struct ExpressionParser {
    private let tokens: [Token]
    private var position = 0

    init(tokens: [Token]) {
        self.tokens = tokens
    }

    var isAtEnd: Bool { position >= tokens.count }

    private var currentToken: Token? { position < tokens.count ? tokens[position] : nil }
    private var previousToken: Token? { position > 0 ? tokens[position - 1] : nil }

    mutating func parseExpression() throws -> LinearExpression {
        var result = try parseTerm()
        while case .symbol(let sign)? = currentToken, sign == "+" || sign == "-" {
            position += 1
            let operand = try parseTerm()
            result = sign == "+" ? result + operand : result - operand
        }
        return result
    }

    private mutating func parseTerm() throws -> LinearExpression {
        var result = try parseFactor()
        while let token = currentToken {
            switch token {
            case .symbol("*"):
                position += 1
                result = try multiply(result, try parseFactor())
            case .symbol("/"):
                position += 1
                let divisor = try parseFactor()
                guard divisor.isConstant, divisor.constant != 0 else {
                    throw LineaError.nonLinear("division by a non-constant or zero")
                }
                result = result.scaled(by: 1 / divisor.constant)
            case .identifier, .symbol("("):
                guard case .number? = previousToken else { return result }
                result = try multiply(result, try parseFactor())
            default:
                return result
            }
        }
        return result
    }

    private mutating func parseFactor() throws -> LinearExpression {
        guard let token = currentToken else {
            throw LineaError.syntax("unexpected end of expression")
        }
        position += 1
        switch token {
        case .number(let value):
            return LinearExpression(constant: value)
        case .identifier(let name):
            return LinearExpression(coefficients: [name: 1])
        case .symbol("-"):
            return try parseFactor().scaled(by: -1)
        case .symbol("+"):
            return try parseFactor()
        case .symbol("("):
            let inner = try parseExpression()
            guard currentToken == .symbol(")") else {
                throw LineaError.syntax("missing ')'")
            }
            position += 1
            return inner
        default:
            throw LineaError.syntax("unexpected token \(token)")
        }
    }

    private func multiply(_ lhs: LinearExpression, _ rhs: LinearExpression) throws -> LinearExpression {
        if lhs.isConstant { return rhs.scaled(by: lhs.constant) }
        if rhs.isConstant { return lhs.scaled(by: rhs.constant) }
        throw LineaError.nonLinear("product of two variables")
    }
}
