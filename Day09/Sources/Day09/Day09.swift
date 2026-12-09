import Shared

@main
struct App {
    static func main() {
        print("Part 1: ", part1(input))
        print("Part 2: ", part2(input) ?? "not implemented")
    }
}

func part1(_ input: String) -> Int {
    let board = Matrix(convertInputToMatrixOfCharacters(input))
    let repairedBoard = repairBoard(board)
    return timeToPrint(repairedBoard)
}

func part2(_ input: String) -> Int? {
    nil
}

func timeToPrint(_ board: Matrix<Character>) -> Int {
    let connectionPrintTimeMap: [Character: Int] = [
        "|": 2,
        "-": 3,
        "F": 5,
        "7": 7,
        "L": 11,
        "J": 13
    ]

    var result = 0

    for y in 0 ..< board.height {
        for x in 0 ..< board.width {
            let coordinate = Vector(x: x, y: y)
            let character = board[coordinate]
            if let connectionValue = connectionPrintTimeMap[character] {
                let positionFactor = 1 + y + x * 1000
                result += positionFactor * connectionValue
            }
        }
    }

    return result
}

func repairBoard(_ board: Matrix<Character>) -> Matrix<Character> {
    var repairedBoard = board

    var unknownsRemaining = unknowns(repairedBoard)
    var unknownCount = Int.max

    while unknownsRemaining.count < unknownCount {
        unknownCount = unknownsRemaining.count

        for unknown in unknownsRemaining {
            let possibleValues = possibleValuesFor(unknown, in: repairedBoard)
            if possibleValues.count == 1 {
                repairedBoard.changeValue(at: unknown, to: possibleValues[0])
            }
        }

        unknownsRemaining = unknowns(repairedBoard)
    }

    return repairedBoard
}

enum Connection {
    case north, east, south, west

    var inverse: Connection {
        switch self {
        case .east: return .west
        case .west: return .east
        case .north: return .south
        case .south: return .north
        }
    }

    var offset: Vector {
        switch self {
        case .east: return Vector(x: 1, y: 0)
        case .west: return Vector(x: -1, y: 0)
        case .north: return Vector(x: 0, y: -1)
        case .south: return Vector(x: 0, y: 1)
        }
    }
}

extension Character {
    var connections: [Connection] {
        switch self {
        case "|": return [.north, .south]
        case "-": return [.east, .west]
        case ".": return [.east, .north, .south, .west]
        case "F": return [.east, .south]
        case "L": return [.east, .north]
        case "7": return [.west, .south]
        case "J": return [.west, .north]
        
        default:
            return []
        }
    }

    var blocks: [Connection] {
        switch self {
        case "-": return [.north, .south]
        case "|": return [.east, .west]
        case ".": return [.north, .south, .east, .west]
        case "J": return [.east, .south]
        case "7": return [.east, .north]
        case "L": return [.west, .south]
        case "F": return [.west, .north]

        default:
            return [.north, .south, .east, .west]
        }
    }
}

func possibleValuesFor(_ coord: Vector, in board: Matrix<Character>) -> [Character] {
    var result = [Character]()

    let potentialCircuits: [Character] = [
        "|", "-", "J", "7", "F", "L"
    ]

    for potentialCircuit in potentialCircuits {
        let hasConnectingExits = potentialCircuit.connections.allSatisfy { connection in
            let valueAtTargetLocation = valueAt(coord + connection.offset, in: board)
            return valueAtTargetLocation.connections.map { $0.inverse }.contains(connection)
        }
        let blocksExits = potentialCircuit.blocks.allSatisfy { blocks in
            let valueAtTargetLocation = valueAt(coord + blocks.offset, in: board)
            return valueAtTargetLocation.blocks.map { $0.inverse }.contains(blocks)
        }

        if hasConnectingExits && blocksExits {
            result.append(potentialCircuit)
        }
    }

    return result
}

func valueAt(_ coord: Vector, in board: Matrix<Character>) -> Character {
    board.safeRetrieveValue(at: coord) ?? "#"
}

func unknowns(_ board: Matrix<Character>) -> Set<Vector> {
    var result = Set<Vector>()

    for y in 0 ..< board.height {
        for x in 0 ..< board.width {
            let coordinate = Vector(x: x, y: y)
            if board[coordinate] == "." {
                result.insert(coordinate)
            }
        }
    }

    return result
}

func printBoard(_ board: Matrix<Character>) {
    for row in board.rows {
        var line = ""
        for column in row {
            line += String(column)
        }
        print(line)
    }
}
