import Testing
@testable import Linea

private let accuracy = 1e-9

private func expectEqual(_ actual: Double?, _ expected: Double, sourceLocation: SourceLocation = #_sourceLocation) {
    guard let actual else {
        Issue.record("Expected \(expected), got nil", sourceLocation: sourceLocation)
        return
    }
    #expect(abs(actual - expected) < accuracy, "\(actual) != \(expected)", sourceLocation: sourceLocation)
}

@Suite struct SolvingTests {
    @Test func singleVariable() throws {
        expectEqual(try calculate(["2x + 3 = 11"], find: "x"), 4)
    }

    @Test func twoVariablesFromTwoEquations() throws {
        let solution = try calculate(["x + y = 10", "x - y = 2"], find: ["x", "y"])
        expectEqual(solution["x"], 6)
        expectEqual(solution["y"], 4)
    }

    @Test func underdeterminedVariableIsNil() throws {
        let value: Double? = try calculate(["x + y = 10"], find: "x")
        #expect(value == nil)
    }

    @Test func unknownNameIsNil() throws {
        let value: Double? = try calculate(["x = 1"], find: "y")
        #expect(value == nil)
    }

    @Test func variableDeterminedIndirectlyThroughSharedEquations() throws {
        // "k" is never known, but both equations share it, so a == b == 7.
        let equations = ["k = a + 5", "k = b + 5", "b = 7", "c = (a + b) / 2"]
        expectEqual(try calculate(equations, find: "c"), 7)
    }

    @Test func equalOffsetsFromSameBaseUnifyPoints() throws {
        let equations = ["KF = TBVPGS + 1", "KF = HBN + 1", "X = TBVPGS + 5", "HBN = 3"]
        expectEqual(try calculate(equations, find: "X"), 8)
    }

    @Test func redundantConsistentEquationsAreAccepted() throws {
        expectEqual(try calculate(["x = 1", "x = 1", "y = x + 1"], find: "y"), 2)
    }

    @Test func largeCoordinatesKeepPrecision() throws {
        let equations = ["a = 14000", "b = a + 3500.5", "c = (a + b) / 2"]
        expectEqual(try calculate(equations, find: "c"), 15750.25)
    }

    @Test func blankLinesAreIgnored() throws {
        expectEqual(try calculate(["", "x = 2", "   "], find: "x"), 2)
    }
}

@Suite struct ParsingTests {
    @Test func parenthesesAndDivision() throws {
        expectEqual(try calculate(["a = 10", "b = 20", "c = (a + b) / 2"], find: "c"), 15)
    }

    @Test func implicitMultiplicationAfterNumber() throws {
        expectEqual(try calculate(["3(x + 1) = 12"], find: "x"), 3)
    }

    @Test func unaryMinus() throws {
        expectEqual(try calculate(["-x = 5"], find: "x"), -5)
        expectEqual(try calculate(["x = 3 - -2"], find: "x"), 5)
    }

    @Test func negativeOffset() throws {
        expectEqual(try calculate(["A = 100", "B = A + -91"], find: "B"), 9)
    }
}

@Suite struct ErrorTests {
    @Test func productOfVariablesIsNonLinear() {
        #expect(throws: LineaError.nonLinear("product of two variables")) {
            try LinearSystem(["x * y = 4"])
        }
    }

    @Test func divisionByVariableIsNonLinear() {
        #expect(throws: LineaError.nonLinear("division by a non-constant or zero")) {
            try LinearSystem(["2 / x = 1"])
        }
    }

    @Test func missingEqualsIsSyntaxError() {
        #expect(throws: LineaError.self) { try LinearSystem(["x + 1"]) }
    }

    @Test func twoEqualsIsSyntaxError() {
        #expect(throws: LineaError.self) { try LinearSystem(["x = 1 = 2"]) }
    }

    @Test func unexpectedCharacterIsSyntaxError() {
        #expect(throws: LineaError.syntax("unexpected character '$'")) {
            try LinearSystem(["x = $"])
        }
    }

    @Test func missingParenthesisIsSyntaxError() {
        #expect(throws: LineaError.syntax("missing ')'")) { try LinearSystem(["(x = 1"]) }
    }

    @Test func implicitMultiplicationBetweenNumbersIsRejected() {
        #expect(throws: LineaError.self) { try LinearSystem(["x = 2 3"]) }
    }

    @Test func implicitMultiplicationAfterVariableIsRejected() {
        #expect(throws: LineaError.self) { try LinearSystem(["x = 2a b"]) }
    }

    @Test func contradictingEquationsAreInconsistent() {
        #expect(throws: LineaError.inconsistent) {
            let _: Double? = try calculate(["x = 1", "x = 2"], find: "x")
        }
    }
}

@Suite struct IntegerResultTests {
    @Test func returnsInteger() throws {
        let value: Int? = try calculate(["2x + 3 = 11"], find: "x")
        #expect(value == 4)
    }

    @Test func unknownIsNil() throws {
        let value: Int? = try calculate(["x + y = 10"], find: "x")
        #expect(value == nil)
    }

    @Test func fractionalThrows() {
        #expect(throws: LineaError.self) {
            let _: Int? = try calculate(["2x = 7"], find: "x")
        }
    }
}
