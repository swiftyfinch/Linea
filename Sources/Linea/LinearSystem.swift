/// Absolute threshold below which a matrix coefficient is treated as zero.
private let coefficientTolerance = 1e-9
/// Threshold for contradiction checks, relative to the largest constant in the system.
private let relativeConstantTolerance = 1e-9

/// A system of linear equations parsed from text.
public struct LinearSystem {
    private let equations: [LinearExpression]

    /// Each element is one equation, e.g. "2x + 3 = y". Blank lines are ignored.
    public init(_ lines: [String]) throws {
        equations = try lines
            .filter { !$0.allSatisfy(\.isWhitespace) }
            .map(parseEquation)
    }

    /// Returns every variable that has a unique solution.
    /// Variables that stay free (underdetermined) are omitted.
    ///
    /// - Throws: ``LineaError/inconsistent`` if the equations contradict each other.
    public func solve() throws -> [String: Double] {
        let variables = Array(Set(equations.flatMap { $0.coefficients.keys })).sorted()
        let constantColumn = variables.count

        var matrix = makeAugmentedMatrix(variables: variables)
        let largestConstant = matrix.map { abs($0[constantColumn]) }.max() ?? 0

        let pivotRowByColumn = reduceToReducedRowEchelonForm(&matrix, constantColumn: constantColumn)
        let rank = pivotRowByColumn.compactMap { $0 }.count
        try ensureConsistent(matrix, rank: rank, constantColumn: constantColumn, largestConstant: largestConstant)

        var solution: [String: Double] = [:]
        for (column, variable) in variables.enumerated() {
            guard let row = pivotRowByColumn[column] else { continue }
            // A pivot variable is unique only if its row has no free columns.
            let dependsOnFreeVariable = (0..<constantColumn).contains {
                $0 != column && abs(matrix[row][$0]) > coefficientTolerance
            }
            if !dependsOnFreeVariable {
                solution[variable] = matrix[row][constantColumn]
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
        constantColumn: Int
    ) -> [Int?] {
        var pivotRowByColumn = [Int?](repeating: nil, count: constantColumn)
        var pivotRow = 0

        for column in 0..<constantColumn where pivotRow < matrix.count {
            var bestRow = pivotRow
            for row in pivotRow..<matrix.count where abs(matrix[row][column]) > abs(matrix[bestRow][column]) {
                bestRow = row
            }
            guard abs(matrix[bestRow][column]) > coefficientTolerance else { continue }

            matrix.swapAt(pivotRow, bestRow)
            let pivot = matrix[pivotRow][column]
            for columnIndex in column...constantColumn {
                matrix[pivotRow][columnIndex] /= pivot
            }

            for row in 0..<matrix.count where row != pivotRow && abs(matrix[row][column]) > coefficientTolerance {
                let factor = matrix[row][column]
                for columnIndex in column...constantColumn {
                    matrix[row][columnIndex] -= factor * matrix[pivotRow][columnIndex]
                }
            }

            pivotRowByColumn[column] = pivotRow
            pivotRow += 1
        }
        return pivotRowByColumn
    }

    /// Rows below the rank have no coefficients left, so a non-zero constant means "0 = c".
    private func ensureConsistent(
        _ matrix: [[Double]],
        rank: Int,
        constantColumn: Int,
        largestConstant: Double
    ) throws {
        let tolerance = relativeConstantTolerance * max(1, largestConstant)
        for row in rank..<matrix.count where abs(matrix[row][constantColumn]) > tolerance {
            throw LineaError.inconsistent
        }
    }
}
