public enum LineaError: Error, CustomStringConvertible {
    case syntax(String)
    case nonLinear(String)

    public var description: String {
        switch self {
        case .syntax(let message): return "Syntax error: \(message)"
        case .nonLinear(let message): return "Non-linear expression: \(message)"
        }
    }
}

private enum Token: Equatable {
    case number(Double)
    case identifier(String)
    case symbol(Character)
}

private func tokenize(_ text: String) throws -> [Token] {
    var tokens: [Token] = []
    let characters = Array(text)
    var index = 0

    while index < characters.count {
        let character = characters[index]

        if character.isWhitespace {
            index += 1
        } else if character.isNumber || character == "." {
            var end = index
            while end < characters.count, characters[end].isNumber || characters[end] == "." {
                end += 1
            }
            let literal = String(characters[index..<end])
            guard let value = Double(literal) else {
                throw LineaError.syntax("bad number '\(literal)'")
            }
            tokens.append(.number(value))
            index = end
        } else if character.isLetter || character == "_" {
            var end = index
            while end < characters.count,
                  characters[end].isLetter || characters[end].isNumber || characters[end] == "_" {
                end += 1
            }
            tokens.append(.identifier(String(characters[index..<end])))
            index = end
        } else if "+-*/()=".contains(character) {
            tokens.append(.symbol(character))
            index += 1
        } else {
            throw LineaError.syntax("unexpected character '\(character)'")
        }
    }
    return tokens
}

/// Recursive descent parser. Supports + - * /, parentheses, unary signs
/// and implicit multiplication ("2x", "3(x+1)").
private struct ExpressionParser {
    let tokens: [Token]
    var position = 0

    var currentToken: Token? { position < tokens.count ? tokens[position] : nil }
    var isAtEnd: Bool { position >= tokens.count }

    mutating func parseExpression() throws -> LinearExpression {
        var result = try parseTerm()
        while case .symbol(let sign)? = currentToken, sign == "+" || sign == "-" {
            position += 1
            let operand = try parseTerm()
            result = sign == "+" ? result + operand : result - operand
        }
        return result
    }

    mutating func parseTerm() throws -> LinearExpression {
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
            case .number, .identifier, .symbol("("):
                // Implicit multiplication, e.g. "2x" or "3(x+1)".
                result = try multiply(result, try parseFactor())
            default:
                return result
            }
        }
        return result
    }

    mutating func parseFactor() throws -> LinearExpression {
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
        throw LineaError.syntax("trailing tokens in '\(line)'")
    }
    return left - right
}
