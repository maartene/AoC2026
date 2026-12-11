import Shared

@main
struct App {
    static func main() {
        print("Part 1: ", part1(input))
        print("Part 2: ", part2(input))
    }
}

func part1(_ input: String) -> Int {
    let program = parseInput(input)
    return executeProgram(2026, in: program)
}

func part2(_ input: String) -> Int {
    let program = parseInput(input)
    let reversedProgram: [Instruction] = program.reversed()
    return countLocationIDsOfItem(2026, reversedProgram: reversedProgram)
}

func executeProgram(_ startValue: Int, in program: [Instruction]) -> Int {
    var accumulator = startValue

    for instruction in program {
        instruction.execute(&accumulator)
    }

    return accumulator
}

func countLocationIDsOfItem(_ item: Int, reversedProgram: [Instruction]) -> Int {
    var acceptableRanges = [item...item]

    for instruction in reversedProgram {
        let newAcceptableRanges = acceptableRanges.flatMap {
            instruction.acceptableAccumulatorRangesFor($0)
        }
        acceptableRanges = mergeRanges(newAcceptableRanges)
    }

    return acceptableRanges.reduce(0) { $0 + $1.count }
}

/// Sorts the ranges and merges any that overlap or touch, so no value is counted twice.
func mergeRanges(_ ranges: [ClosedRange<Int>]) -> [ClosedRange<Int>] {
    let sortedRanges = ranges.sorted { $0.lowerBound < $1.lowerBound }
    var result = [ClosedRange<Int>]()

    for range in sortedRanges {
        if let last = result.last, range.lowerBound <= last.upperBound + 1 {
            result[result.count - 1] = last.lowerBound ... max(last.upperBound, range.upperBound)
        } else {
            result.append(range)
        }
    }

    return result
}

struct Instruction: Equatable, Hashable {
    let lhs: Value
    let rhs: Value
    let operation: Operator
    let condition: Condition?

    static func make(from string: String) -> Instruction? {
        let parts = string.split(separator: "if")
            .map { String($0) }

        let subParts = parts[0].split(separator: " ")
            .map { String($0) }

        let lhs = Value.make(from: subParts[2])!
        let op = subParts[3] == "+" ? Operator.add : Operator.substract
        let rhs = Value.make(from: subParts[4])!

        let condition: Condition?
        if parts.count > 1 {
            condition = Condition.make(from: parts[1])
        } else {
            condition = nil
        }

        return Instruction(lhs: lhs, rhs: rhs, operation: op, condition: condition)
    }

    func execute(_ accumulator: inout Int) {
        accumulator = execute(accumulator)
    }

    func execute(_ accumulator: Int) -> Int {
        let intermediateResult = switch operation {
        case .add:
            lhs.value(accumulator) + rhs.value(accumulator)
        case .substract:
            lhs.value(accumulator) - rhs.value(accumulator)
        }

        if let condition {
            if condition.evaluate(accumulator) {
                return intermediateResult
            } else {
                return accumulator
            }
        } else {
            return intermediateResult
        }
    }

    var inverseWithoutCondition: Instruction {
        switch operation {
        case .add:
            switch lhs {
            case .number(_): return Instruction(lhs: rhs, rhs: lhs, operation: .substract, condition: nil)
            case .accumulator: return Instruction(lhs: lhs, rhs: rhs, operation: .substract, condition: nil)
            }
        case .substract:
            switch lhs {
            case .number(_): return Instruction(lhs: lhs, rhs: rhs, operation: .substract, condition: nil)
            case .accumulator: return Instruction(lhs: lhs, rhs: rhs, operation: .add, condition: nil)
            }
        }
    }

    func acceptableAccumulatorValuesFor(_ requestedValue: Int) -> Set<Int> {
        let calculatedInputValue = inverseWithoutCondition.execute(requestedValue)

        var result = Set<Int>()
        if execute(calculatedInputValue) == requestedValue {
            result.insert(calculatedInputValue)
        }

        if execute(requestedValue) == requestedValue {
            result.insert(requestedValue)
        }

        return result
    }

    func acceptableAccumulatorRangesFor(_ requestedRange: ClosedRange<Int>) -> [ClosedRange<Int>] {
        // Inverting `n - acc` flips the order of the bounds, so normalize with min/max.
        let invertedLower = inverseWithoutCondition.execute(requestedRange.lowerBound)
        let invertedUpper = inverseWithoutCondition.execute(requestedRange.upperBound)
        let invertedRange = min(invertedLower, invertedUpper) ... max(invertedLower, invertedUpper)

        guard let condition else {
            return [invertedRange]
        }

        // Inputs where the condition holds were transformed; inputs where it fails passed through unchanged.
        return [
            invertedRange.clampedIfOverlapping(to: condition.trueRange),
            requestedRange.clampedIfOverlapping(to: condition.falseRange),
        ].compactMap { $0 }
    }
}

extension ClosedRange {
    func clampedIfOverlapping(to limits: ClosedRange<Bound>) -> ClosedRange<Bound>? {
        overlaps(limits) ? clamped(to: limits) : nil
    }
}

enum Value: Equatable, Hashable {
    case number(Int)
    case accumulator

    static func make(from string: String) -> Value? {
        if string == "acc" {
            return .accumulator
        } else if let number = Int(string) {
            return .number(number)
        } else {
            return nil
        }
    }

    func value(_ accumulator: Int) -> Int {
        switch self {
        case .accumulator: return accumulator
        case .number(let number): return number
        }
    }

    var numberValue: Int? {
        switch self {
        case .accumulator: return nil
        case .number(let number): return number
        }
    }
}

enum Operator {
    case add
    case substract
}

enum Condition: Equatable, Hashable {
    case lessThan(Int)
    case moreThan(Int)

    static func make(from string: String) -> Condition? {
        let parts = string.split(separator: " ")
        guard parts.count == 3 else {
            return nil
        }

        if let number = Int(parts[2]) {
            let condition = parts[1] == "<" ? Condition.lessThan(number) : Condition.moreThan(number)
            return condition
        }
        return nil
    }

    func evaluate(_ accumulator: Int) -> Bool {
        switch self {
        case .lessThan(let number):
            return accumulator < number
        case .moreThan(let number):
            return accumulator > number
        }
    }

    var trueRange: ClosedRange<Int> {
        switch self {
        case .lessThan(let number): Int.min ... (number - 1)
        case .moreThan(let number): (number + 1) ... Int.max
        }
    }

    var falseRange: ClosedRange<Int> {
        switch self {
        case .lessThan(let number): number ... Int.max
        case .moreThan(let number): Int.min ... number
        }
    }

    func adding(_ delta: Int) -> Condition {
        switch self {
        case .lessThan(let number): return .lessThan(number + delta)
        case .moreThan(let number): return .moreThan(number + delta)
        }
    }
}

func parseInput(_ input: String) -> [Instruction] {
    let lines = input.split(separator: "\n")
        .map { String($0) }

    return lines.compactMap {
        Instruction.make(from: $0)
    }
}

extension Instruction: CustomStringConvertible {
    var description: String {
        "acc = \(lhs) \(operation) \(rhs) \(condition, default: "")".trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

extension Value: CustomStringConvertible {
    var description: String {
        switch self {
        case .accumulator: "acc"
        case .number(let number): String(number)
        }
    }
}

extension Operator: CustomStringConvertible {
    var description: String {
        switch self {
        case .add: "+"
        case .substract: "-"
        }
    }
}

extension Condition: CustomStringConvertible {
    var description: String {
        switch self {
        case .lessThan(let number): "if acc < \(number)"
        case .moreThan(let number): "if acc > \(number)"
        }
    }
}
