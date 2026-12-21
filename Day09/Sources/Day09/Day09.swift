import Shared

@main
struct App {
    static func main() {
        print("Part 1: ", part1(input))
        print("Part 2: ", part2(input) ?? "Failed to trace path")
    }
}

func part1(_ input: String) -> Int {
    let boardMatrix = Matrix(convertInputToMatrixOfCharacters(input))

    do {
        var board = try Board(boardMatrix)
        try board.repairBoard()
        return timeToPrint(board.toMatrix)
    } catch {
        fatalError("Error repairing board: \(error)")
    }
}

func part2(_ input: String) -> Int? {
    let boardMatrix = Matrix(convertInputToMatrixOfCharacters(input))

    do {
        let board = try Board(boardMatrix)

        guard let tracedBoard = tracePathThrough(board) else {
            return nil
        }

        return timeToPrint(tracedBoard.toMatrix)
    } catch {
        fatalError("Error repairing board: \(error)")
    }
}

func timeToPrint(_ board: Matrix<Character>) -> Int {
    let connectionPrintTimeMap: [Character: Int] = [
        "|": 2,
        "-": 3,
        "F": 5,
        "7": 7,
        "L": 11,
        "J": 13,
    ]

    var result = 0

    for y in 0..<board.height {
        for x in 0..<board.width {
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

func tracePathThrough(_ board: Board) -> Board? {
    var queue = [board]

    var step = 0
    var illegalBoardCount = 0
    var smallLoopCount = 0
    var contradictionCount = 0
    while queue.isEmpty == false {
        step += 1
        let board = queue.removeFirst()

        if step % 100 == 0 {
            print("Step: \(step), Queue: \(queue.count), Main path: \(board.unionFind.setSize(of: 0))/\(board.expectedCircuitCount), Illegal boards: \(illegalBoardCount), Small loops: \(smallLoopCount), Contradiction: \(contradictionCount)")
        }

        if board.isComplete {
            return board
        }

        guard let currentPosition = board.firstPositionWithOneOn else {
            continue
        }


        let unknownDirections = board.edges(for: currentPosition)
            .filter { $0.1 == .unknown }
            .map { $0.0 }

        for exit in unknownDirections {
            var next = board
            do {
                for direction in unknownDirections {
                    try next.setEdge(currentPosition, direction, to: (direction == exit) ? .on : .off)
                }

                try next.repairBoard()
                queue.insert(next, at: 0)
            } catch {
                switch error {
                case .smallLoop: smallLoopCount += 1
                case .contradition: contradictionCount += 1
                case .illegalBoard: illegalBoardCount += 1
                }
            }
        }
    }

    printBoard(board.toMatrix)
    return nil
}

enum Connection: CaseIterable {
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

let potentialCircuits: [Character] = [
    "|", "-", "J", "7", "F", "L",
]

func printBoard(_ board: Matrix<Character>) {
    for row in board.rows {
        var line = ""
        for column in row {
            line += String(column)
        }
        print(line)
    }
}
