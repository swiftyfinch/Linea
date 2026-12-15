/// A system of linear equations parsed from text.
public struct LinearSystem {
    private var equations: [LinearExpression] = []

    /// Each element is one equation, e.g. "2x + 3 = y".
    public init(_ lines: [String]) throws {
        for line in lines where !line.allSatisfy({ $0.isWhitespace }) {
            equations.append(try parseEquation(line))
        }
    }

    /// Returns every variable that has a unique solution.
    /// Variables that stay free (underdetermined) are omitted.
    public func solve() -> [String: Double] {
        let variables = Array(Set(equations.flatMap { $0.coefficients.keys })).sorted()
        var matrix = makeAugmentedMatrix(variables: variables)
        let pivotRowByColumn = reduceToReducedRowEchelonForm(&matrix, variableCount: variables.count)

        var solution: [String: Double] = [:]
        for (column, variable) in variables.enumerated() {
            guard let row = pivotRowByColumn[column] else { continue }
            // A pivot variable is unique only if its row has no free columns.
            let dependsOnFreeVariable = (0..<variables.count).contains {
                $0 != column && abs(matrix[row][$0]) > tolerance
            }
            if !dependsOnFreeVariable {
                solution[variable] = matrix[row][variables.count]
            }
        }
        return solution
    }

    /// One row per equation: variable coefficients followed by the right-hand side.
    private func makeAugmentedMatrix(variables: [String]) -> [[Double]] {
        let columnByVariable = Dictionary(
            uniqueKeysWithValues: variables.enumerated().map { ($1, $0) }
        )
        let constantColumn = variables.count

        return equations.map { equation in
            var row = [Double](repeating: 0, count: variables.count + 1)
            for (variable, coefficient) in equation.coefficients {
                row[columnByVariable[variable]!] = coefficient
            }
            row[constantColumn] = -equation.constant
            return row
        }
    }

    /// Gauss-Jordan elimination with partial pivoting.
    /// Returns, for each variable column, the row holding its pivot (nil if the variable is free).
    private func reduceToReducedRowEchelonForm(
        _ matrix: inout [[Double]],
        variableCount: Int
    ) -> [Int?] {
        let lastColumn = variableCount
        var pivotRowByColumn = [Int?](repeating: nil, count: variableCount)
        var pivotRow = 0

        for column in 0..<variableCount where pivotRow < matrix.count {
            var bestRow = pivotRow
            for row in pivotRow..<matrix.count where abs(matrix[row][column]) > abs(matrix[bestRow][column]) {
                bestRow = row
            }
            guard abs(matrix[bestRow][column]) > tolerance else { continue }

            matrix.swapAt(pivotRow, bestRow)
            let pivot = matrix[pivotRow][column]
            for k in column...lastColumn { matrix[pivotRow][k] /= pivot }

            for row in 0..<matrix.count where row != pivotRow && abs(matrix[row][column]) > tolerance {
                let factor = matrix[row][column]
                for k in column...lastColumn {
                    matrix[row][k] -= factor * matrix[pivotRow][k]
                }
            }

            pivotRowByColumn[column] = pivotRow
            pivotRow += 1
        }
        return pivotRowByColumn
    }
}

private let tolerance = 1e-9
