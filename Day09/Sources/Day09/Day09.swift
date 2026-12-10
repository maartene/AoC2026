import Shared

@main
struct App {
    static func main() {
        print("Part 1: ", part1(input))
        print("Part 2: ", part2(input))
    }
}

func part1(_ input: String) -> Int {
    let board = Matrix(convertInputToMatrixOfCharacters(input))
    let repairedBoard = repairBoard(board)
    return timeToPrint(repairedBoard)
}

func part2(_ input: String) -> Int {
    let board = Matrix(convertInputToMatrixOfCharacters(input))
    let repairedBoard = repairBoard(board)
    let tracedBoard = tracePathThrough(repairedBoard)
    return timeToPrint(tracedBoard)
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

func followPath(in board: Matrix<Character>, path: [Vector] = [.zero]) -> [Vector] {
    guard let currentPosition = path.last else {
        return []
    }

    let currentPositionValue = valueAt(currentPosition, in: board)
    if currentPositionValue == "." {
        return path
    }

    let previousPosition = path.count > 1 ? path[path.count - 2] : nil

    guard let nextPosition = nextPosition(previousPosition: previousPosition, currentPosition: currentPosition, connector: currentPositionValue) else {
        //print("Could not find nextPosition")
        return []
    }

    guard path.dropFirst().contains(nextPosition) == false else {
        //print("Circular path", nextPosition)
        return []
    }

    var updatedPath = path
    updatedPath.append(nextPosition)
    if pathIsComplete(updatedPath) {
        //print("Return complete path: \(path)")
        return updatedPath
    }

    return followPath(in: board, path: updatedPath)
}

func pathIsComplete(_ path: [Vector]) -> Bool {
    path.count > 2 &&
    path.last == path.first &&
    path.first != nil
}

func printPath(_ path: [Vector], in board: Matrix<Character>) {
    var result = board

    for i in 0 ..< min(path.count, 10) {
        result.changeValue(at: path[i], to: Character(String(i)))
    }

    printBoard(result)
}

func tracePathThrough(_ board: Matrix<Character>) -> Matrix<Character> {
    let potentialCircuits: [Character] = [
        "|", "-", "J", "7", "F", "L"
    ]

    let unknownCosts = unknowns(board).map {
        1 + $0.y + $0.x * 1000
    }.reduce(0, +)

    struct Entry: Hashable {
        let board: Matrix<Character>
        let estimatedCost: Int
    }

    var queue = PriorityQueue<Entry>() {
        $0.estimatedCost < $1.estimatedCost
    }
    queue.push(Entry(board: board, estimatedCost: unknownCosts))

    var visited = Set<Int>()

    let expectedPathCount = 1 + board.count { $0 != "#" }



    var step = 0
    while queue.isEmpty == false {
        step += 1
        let entry = queue.pop()!
        visited.insert(entry.board.hashValue)

        //printBoard(entry)
        if step % 10_000 == 0 {
            print(step, queue.count, unknowns(entry.board).count)
        }

        let path = followPath(in: entry.board)

        if path == [] {

        } else if pathIsComplete(path) &&
                    path.count == expectedPathCount
        {
            return entry.board
        } else {
            let currentPosition = path.last!
            let previousPosition = path.count > 1 ? path[path.count - 2] : nil

            for potentialCircuit in potentialCircuits {
                let nextPosition = potentialCircuit.connections.map {
                    $0.offset + currentPosition
                }.first { $0 != previousPosition }!

                if canConnect(currentPosition: currentPosition, nextPosition: nextPosition, circuit: potentialCircuit, in: entry.board) {
                    var updatedBoard = entry.board
                    updatedBoard.changeValue(at: currentPosition, to: potentialCircuit)
                    if visited.contains(updatedBoard.hashValue) == false {
                        let costDelta = 1 + currentPosition.y + currentPosition.x * 1000
                        queue.push(Entry(board: updatedBoard, estimatedCost: entry.estimatedCost - costDelta))
                    }
                }
            }
        }
    }

    fatalError("Unable to trace path")

}

func canConnect(currentPosition: Vector, nextPosition: Vector, circuit: Character, in board: Matrix<Character>) -> Bool {
    let nextPositionValue = valueAt(nextPosition, in: board)
    if nextPositionValue == "." {
        return true
    }

    let nextConnections = nextPositionValue.connections.map { $0 }
        .map { nextPosition + $0.offset  }
    return nextConnections.contains(currentPosition)
}

func nextPosition(previousPosition: Vector?, currentPosition: Vector, connector: Character) -> Vector? {
    guard let previousPosition else {
        switch connector {
        case "L": return currentPosition + Vector(x: 0, y: -1)
        case "J": return currentPosition + Vector(x: 0, y: -1)
        case "F": return currentPosition + Vector(x: 0, y: 1)
        case "7": return currentPosition + Vector(x: 0, y: 1)
        case "|": return currentPosition + Vector(x: 0, y: 1)
        case "-": return currentPosition + Vector(x: 1, y: 0)
        default:
            return nil
        }
    }

    let offset = previousPosition - currentPosition
    switch connector {
    case "L":
        if offset == Vector(x: 1, y: 0) {
            return currentPosition + Vector(x: 0, y: -1)
        } else if offset == Vector(x: 0, y: -1) {
            return currentPosition + Vector(x: 1, y: 0)
        }
    case "J":
        if offset == Vector(x: -1, y: 0) {
            return currentPosition + Vector(x: 0, y: -1)
        } else if offset == Vector(x: 0, y: -1) {
            return currentPosition + Vector(x: -1, y: 0)
        }
    case "F":
        if offset == Vector(x: 1, y: 0) {
            return currentPosition + Vector(x: 0, y: 1)
        } else if offset == Vector(x: 0, y: 1) {
            return currentPosition + Vector(x: 1, y: 0)
        }
    case "7":
        if offset == Vector(x: -1, y: 0) {
            return currentPosition + Vector(x: 0, y: 1)
        } else if offset == Vector(x: 0, y: 1) {
            return currentPosition + Vector(x: -1, y: 0)
        }
    case "-":
        if offset == Vector(x: -1, y: 0) {
            return currentPosition + Vector(x: 1, y: 0)
        } else if offset == Vector(x: 1, y: 0) {
            return currentPosition + Vector(x: -1, y: 0)
        }
    case "|":
        if offset == Vector(x: 0, y: -1) {
            return currentPosition + Vector(x: 0, y: 1)
        } else if offset == Vector(x: 0, y: 1) {
            return currentPosition + Vector(x: 0, y: -1)
        }
    default:
        break
    }

    return nil
}
