enum Token: Equatable {
    case number(Double)
    case identifier(String)
    case symbol(Character)
}

func tokenize(_ text: String) throws -> [Token] {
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
