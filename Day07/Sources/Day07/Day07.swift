import Foundation
import Shared

@main
struct App {
    static func main() {
        print("Part 1: ", part1(input))
        print("Part 2: ", part2(input))
    }
}

func part1(_ input: String) -> String {
    let instructions = Set(
        input.split(separator: "\n")
            .map { String($0) }
            .compactMap { Instruction.make($0) }
    )

    return positionOf("SHOVEL", in: instructions)
}

func part2(_ input: String) -> String {
    let instructions = Set(
        input.split(separator: "\n")
            .map { String($0) }
            .compactMap { Instruction.make($0) }
    )

    return positionOf2("X", in: instructions)
}

func positionOf(_ string: String, in instructions: Set<Instruction>) -> String {

    let result = getInstructionFor(string, in: instructions).value(in: instructions)

    return "\(result.x),\(result.y)"

}

func positionOf2(_ string: String, in instructions: Set<Instruction>) -> String {
    let allKeys = Array(Set(instructions.flatMap { $0.relatedKeys }))

    var keyColumnMap = [String: Int]()
    for i in 0..<allKeys.count {
        keyColumnMap[allKeys[i]] = i
    }

    // K is at c: K = 1, constant c
    // K is d from F: K = 1, F = -1, constant d
    // K is between A and B: K = 2, A = -1, B = -1, constant 0
    var xRows = [[Double]]()
    for instruction in instructions {
        var row = Array(repeating: 0.0, count: allKeys.count + 1)
        switch instruction.kind {
        case .absolute(let vector):
            row[keyColumnMap[instruction.resultKey]!] = 1
            row[allKeys.count] = Double(vector.x)
        case .delta(let vector, let key):
            row[keyColumnMap[instruction.resultKey]!] = 1
            row[keyColumnMap[key]!] = -1
            row[allKeys.count] = Double(vector.x)
        case .between(let v1, let v2):
            row[keyColumnMap[instruction.resultKey]!] = 2
            row[keyColumnMap[v1]!] = -1
            row[keyColumnMap[v2]!] = -1
        }
        xRows.append(row)
    }

    var yRows = [[Double]]()
    for instruction in instructions {
        var row = Array(repeating: 0.0, count: allKeys.count + 1)
        switch instruction.kind {
        case .absolute(let vector):
            row[keyColumnMap[instruction.resultKey]!] = 1
            row[allKeys.count] = Double(vector.y)
        case .delta(let vector, let key):
            row[keyColumnMap[instruction.resultKey]!] = 1
            row[keyColumnMap[key]!] = -1
            row[allKeys.count] = Double(vector.y)
        case .between(let v1, let v2):
            row[keyColumnMap[instruction.resultKey]!] = 2
            row[keyColumnMap[v1]!] = -1
            row[keyColumnMap[v2]!] = -1
        }
        yRows.append(row)
    }

    let target = keyColumnMap[string]!

    let x = Int(solve(xRows, target: target)!)
    let y = Int(solve(yRows, target: target)!)

    return "\(x),\(y)"

    /// Each row is [coefficients..., constant]. Returns `target` if it is uniquely determined.
    func solve(_ rows: [[Double]], target: Int) -> Double? {
        var rows = rows
        let columnCount = rows[0].count - 1
        var pivotRow = 0
        var pivotRowForColumn = [Int: Int]()

        for column in 0..<columnCount {
            // Use the row with the largest value in this column (numerically stable).
            guard
                let best = (pivotRow..<rows.count).max(by: {
                    abs(rows[$0][column]) < abs(rows[$1][column])
                }),
                abs(rows[best][column]) > 1e-9
            else { continue }
            rows.swapAt(pivotRow, best)

            let pivot = rows[pivotRow][column]
            rows[pivotRow] = rows[pivotRow].map { $0 / pivot }

            for r in rows.indices where r != pivotRow && rows[r][column] != 0 {
                let factor = rows[r][column]
                for c in 0...columnCount { rows[r][c] -= factor * rows[pivotRow][c] }
            }
            pivotRowForColumn[column] = pivotRow
            pivotRow += 1
            if pivotRow == rows.count { break }
        }

        // Target is only determined if no free variables remain in its row.
        guard let r = pivotRowForColumn[target] else { return nil }
        let row = rows[r]
        guard (0..<columnCount).allSatisfy({ $0 == target || abs(row[$0]) < 1e-9 }) else {
            return nil
        }
        return row[columnCount]
    }
}

struct Instruction: Hashable {
    let resultKey: String
    let kind: InstructionKind

    func value(in instructions: Set<Instruction>) -> Vector {
        kind.value(instructions: instructions)
    }

    static func make(_ string: String) -> Instruction? {
        let parts = string.split(separator: " ")
            .map { String($0) }

        switch parts.count {
        case 4:
            return Instruction(resultKey: parts[0], kind: .absolute(Vector(from: parts[3])))
        case 5:
            return Instruction(resultKey: parts[0], kind: .delta(Vector(from: parts[2]), parts[4]))
        case 6:
            return Instruction(resultKey: parts[0], kind: .between(parts[3], parts[5]))
        default:
            return nil
        }
    }

    var relatedKeys: [String] {
        switch kind {
        case .absolute: return [resultKey]
        case .delta(_, let offsetKey): return [resultKey, offsetKey]
        case .between(let v1, let v2): return [resultKey, v1, v2]
        }
    }

    func unknowns(memory: [String: Vector]) -> Int {
        let knownCount = relatedKeys.count { memory.keys.contains($0) }
        return relatedKeys.count - knownCount
    }
}

enum InstructionKind: Hashable {
    case absolute(Vector)
    case delta(Vector, String)
    case between(String, String)

    func value(instructions: Set<Instruction>) -> Vector {
        switch self {
        case .absolute(let position):
            return position
        case .delta(let delta, let from):
            let fromInstruction = getInstructionFor(from, in: instructions)
            return fromInstruction.value(in: instructions) + delta
        case .between(let v1, let v2):
            let v1Instruction = getInstructionFor(v1, in: instructions)
            let v2Instruction = getInstructionFor(v2, in: instructions)
            return (v1Instruction.value(in: instructions) + v2Instruction.value(in: instructions))
                / 2
        }
    }

    var priority: Int {
        switch self {
        case .absolute: return 0
        case .delta: return 1
        case .between: return 2
        }
    }
}

func getInstructionFor(_ key: String, in instructions: Set<Instruction>) -> Instruction {
    instructions.first { $0.resultKey == key }!
}
