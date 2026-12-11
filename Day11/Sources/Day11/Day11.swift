import Shared

@main
struct App {
    static func main() {
        print("Part 1: ", part1(input))
        print("Part 2: ", part2(input) ?? "not implemented")
    }
}

func part1(_ input: String) -> Int {
    let program = parseInput(input)
    return itemIDOfLocation(2026, in: program)
}

func part2(_ input: String) -> Int? {
    nil
}

func itemIDOfLocation(_ locationID: Int, in program: [Instruction]) -> Int {
    var accumulator = locationID

    for instruction in program {
        instruction.execute(&accumulator)
    }

    return accumulator
}

func countLocationIDsOfItem(_ item: Int, in program: [Instruction]) -> Int {
    var result = 0
    var step = 0
    for locationID in -562_949_953_421_312 ... 562_949_953_421_312 {
        step += 1
        if itemIDOfLocation(locationID, in: program) == item {
            result += 1
        }

        if step % 1_000_000 == 0 {
            print(step, "\(Double(step) / 2 * 562_949_953_421_312.0 * 100)%", result)
        }
    }
    return result
}


struct Instruction: Equatable {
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
        let intermediateResult = switch operation {
        case .add:
            lhs.value(accumulator) + rhs.value(accumulator)
        case .substract:
            lhs.value(accumulator) - rhs.value(accumulator)
        }

        if let condition {
            if condition.evaluate(accumulator) {
                accumulator = intermediateResult
            }
        } else {
            accumulator = intermediateResult
        }
    }
}

enum Value: Equatable {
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
}

enum Operator {
    case add
    case substract
}

enum Condition: Equatable {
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
}

func parseInput(_ input: String) -> [Instruction] {
    let lines = input.split(separator: "\n")
        .map { String($0) }

    return lines.compactMap {
        Instruction.make(from: $0)
    }
}
