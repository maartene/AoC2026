import Shared

@main
struct App {
    static func main() {
        print("Part 1: ", part1(input))
        print("Part 2: ", part2(input) ?? "not implemented")
    }
}

func part1(_ input: String) -> String {
    let instructions = input.split(separator: "\n")
        .map { String($0) }
        .compactMap { Instruction.make($0) }

    let instructionsMap = instructions.reduce(into: [String:Instruction]()) { result, instruction in
        result[instruction.key] = instruction.instruction
    }

    return positionOf("SHOVEL", in: instructionsMap)
}

func part2(_ input: String) -> Int? {
    nil
}

func positionOf(_ string: String, in instructions: [String: Instruction]) -> String {
    let result = instructions[string]!.value(instructions: instructions)
    return "\(result.x),\(result.y)"
}

enum Instruction: Hashable {
    case absolute(Vector)
    case delta(Vector, String)
    case between(String, String)

    func value(instructions: [String: Instruction]) -> Vector {
        switch self {
        case .absolute(let position):
            return position
        case .delta(let delta, let from):
            let fromInstruction = instructions[from]!
            return fromInstruction.value(instructions: instructions) + delta
        case .between(let v1, let v2):
            let v1Instruction = instructions[v1]!
            let v2Instruction = instructions[v2]!
            return (v1Instruction.value(instructions: instructions) + v2Instruction.value(instructions: instructions)) / 2
        }
    }

    static func make(_ string: String) -> (key: String, instruction: Instruction)? {
        let parts = string.split(separator: " ")
            .map { String($0) }

        switch parts.count {
        case 4:
            return (parts[0], .absolute(Vector(from: parts[3])))
        case 5:
            return (parts[0], .delta(Vector(from: parts[2]), parts[4]))
        case 6:
            return (parts[0], .between(parts[3], parts[5]))
        default:
            return nil
        }

    }
}
