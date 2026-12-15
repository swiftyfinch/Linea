import XCTest
@testable import Linea

final class LineaTests: XCTestCase {
    private let accuracy = 1e-9

    func testSolvesSingleVariableEquation() throws {
        let x = try XCTUnwrap(calculate(["2x + 3 = 11"], find: "x"))
        XCTAssertEqual(x, 4, accuracy: accuracy)
    }

    func testSolvesTwoVariablesFromTwoEquations() {
        let solution = calculate(["x + y = 10", "x - y = 2"], find: ["x", "y"])

        XCTAssertEqual(solution["x"] ?? .nan, 6, accuracy: accuracy)
        XCTAssertEqual(solution["y"] ?? .nan, 4, accuracy: accuracy)
    }

    func testReturnsNilForUnderdeterminedVariable() {
        XCTAssertNil(calculate(["x + y = 10"], find: "x"))
    }

    func testSolvesVariableDeterminedIndirectlyThroughOtherEquations() throws {
        // "k" is never known, but both equations share it, so a == b == 7.
        let equations = ["k = a + 5", "k = b + 5", "b = 7", "c = (a + b) / 2"]

        let c = try XCTUnwrap(calculate(equations, find: "c"))
        XCTAssertEqual(c, 7, accuracy: accuracy)
    }

    func testRejectsProductOfTwoVariables() {
        XCTAssertThrowsError(try LinearSystem(["x * y = 4"]))
    }
}
