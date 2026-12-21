//
//  Part2.swift
//  Day09
//
//  Created by Maarten Engels on 11/12/2026.
//

import Shared

func tracePathThrough(_ matrix: Matrix<Character>) -> Matrix<Character>?  {
    var board = Board(matrix)
    do {
        try board.repairBoard()
        print(board.toMatrix.count { $0 == "." } )
        return tracePathThrough(board)?.toMatrix
    } catch {
        return nil
    }
}

func tracePathThrough(_ board: Board) -> Board? {
    var queue = [board]

    var step = 0
    var illegalBoardCount = 0
    var smallLoopCount = 0
    while queue.isEmpty == false {
        step += 1
        let board = queue.removeFirst()

        if step % 1000 == 0 {
            print("Step: \(step), Queue: \(queue.count), Path: \(board.path.count)/\(board.expectedCircuitCount), Illegal boards: \(illegalBoardCount), Small loops: \(smallLoopCount)")
        }

        if board.isComplete {
            return board
        }

        let currentPosition = board.path.last!
        let unknownDirections = board.edges(for: currentPosition.position)
            .filter { $0.1 == .unknown }
            .map { $0.0 }

        for exit in unknownDirections {
            var next = board
            for direction in unknownDirections {
                next[currentPosition.position, direction] = (direction == exit) ? .on : .off
            }
            do {
                try next.repairBoard()
                if next.hasSmallLoop == false {
                    queue.insert(next, at: 0)
                } else {
                    smallLoopCount += 1
                }
            } catch {
                illegalBoardCount += 1
            }
        }
    }

    printBoard(board.toMatrix)
    return nil
}

struct Board {
    enum EdgeState {
        case on
        case off
        case unknown
    }

    private var horizontals: [EdgeState]
    private var verticals: [EdgeState]
    let width: Int
    let height: Int
    let expectedCircuitCount: Int
    private(set) var path: [PathEntry]

    init(_ matrix: Matrix<Character>) {
        self.height = matrix.height
        self.width = matrix.width

        horizontals = Array(repeating: .unknown, count: width * height)
        verticals = Array(repeating: .unknown, count: width * height)

        expectedCircuitCount = width * height - matrix.count { $0 == "#" }

        path = []

        interpretMatrix(matrix)

        updatePath()
    }

    var toMatrix: Matrix<Character> {
        var cells = [[Character]]()
        for rowIndex in 0 ..< height {
            var row = [Character]()
            for colIndex in 0 ..< width {
                row.append(characterFor(Vector(x: colIndex, y: rowIndex)))
            }
            cells.append(row)
        }
        return Matrix(cells)
    }

    func characterFor(_ coord: Vector) -> Character {
        guard coord.x >= 0 && coord.x < width && coord.y >= 0 && coord.y < height else {
            return "#"
        }

        let edges = edges(for: coord)

        if edges.contains(where: { $0.1 == .unknown }) {
            return "."
        }

        if edges.allSatisfy( {$0.1 == .off} ) {
            return "#"
        }

        if let character = potentialCircuits.first(where: {
            $0.connections.allSatisfy { connection in
                edges.contains(where: { $0.0 == connection && $0.1 == .on })
            }
        }) {
            return character
        }

        // this one will probably become useful later to check if a character is consistent.
        return "*"
    }

    func edge(_ direction: Connection, for coord: Vector) -> EdgeState {
        switch direction {
        case .north:
            if coord.y > 0 {
                return verticals[indexFor(coord + Vector(x: 0, y: -1))]
            } else {
                return .off // top edge
            }
        case .east:
            if coord.x < width - 1 {
                return horizontals[indexFor(coord)]
            } else {
                return .off // right edge
            }
        case .south:
            if coord.y < height - 1 {
                return verticals[indexFor(coord)]
            } else {
                return .off // bottom edge
            }
        case .west:
            if coord.x > 0 {
                return horizontals[indexFor(coord + Vector.left)]
            } else {
                return .off // left edge
            }
        }
    }

    func edges(for coord: Vector) -> [(Connection, EdgeState)] {
        Connection.allCases.map {
            ($0, self[coord, $0])
        }
    }
    private func indexFor(_ coord: Vector) -> Int {
        width * coord.y + coord.x
    }

    enum BoardError: Error {
        case illegalBoard
    }

    mutating func repairBoard() throws {
        var changeCount: Int?

        while changeCount == nil || changeCount! > 0 {
            changeCount = 0
            for y in 0 ..< height {
                for x in 0 ..< width {
                    let coord = Vector(x: x, y: y)
                    let edges = edges(for: coord)
                    let onCount = edges.count { $0.1 == .on }
                    let offCount = edges.count { $0.1 == .off }

                    if onCount == 3 || offCount == 3 {
                        throw BoardError.illegalBoard
                    }

                    if onCount == 2 {
                        for edge in edges {
                            if edge.1 == .unknown {
                                self[coord, edge.0] = .off
                                changeCount = changeCount! + 1
                            }
                        }
                    }

                    if offCount == 2 {
                        for edge in edges {
                            if edge.1 == .unknown {
                                self[coord, edge.0] = .on
                                changeCount = changeCount! + 1
                            }
                        }
                    }
                }
            }
        }

        updatePath()
    }

    subscript(coord: Vector, direction: Connection) -> EdgeState {
        set {
            switch direction {
            case .north:
                if coord.y > 0 {
                    verticals[indexFor(coord + Vector(x: 0, y: -1))] = newValue
                }
            case .east:
                if coord.x < width - 1 {
                    horizontals[indexFor(coord)] = newValue
                }
            case .south:
                if coord.y < height - 1 {
                    verticals[indexFor(coord)] = newValue
                }
            case .west:
                if coord.x > 0 {
                    horizontals[indexFor(coord + .left)] = newValue
                }
            }
        }
        get {
            edge(direction, for: coord)
        }
    }

    var isComplete: Bool {
        path.count == expectedCircuitCount
    }

    private mutating func interpretMatrix(_ matrix: Matrix<Character>) {
        for y in 0 ..< height {
            for x in 0 ..< width {
                let coord = Vector(x: x, y: y)
                let circuit = matrix[coord]

                if circuit != "." {
                    for connection in circuit.connections {
                        self[coord, connection] = .on
                    }
                    for connection in circuit.blocks {
                        self[coord, connection] = .off
                    }
                }
            }
        }
    }

    struct PathEntry {
        let position: Vector
        let entryDirection: Connection
    }

    private mutating func updatePath() {
        var updatedPath = path.isEmpty ? [PathEntry(position: .zero, entryDirection: .south)] : path

        var currentEntry = updatedPath.last!

        while let nextPosition = nextPosition(from: currentEntry, path: updatedPath) {
            updatedPath.append(nextPosition)
            currentEntry = nextPosition
        }

        path = updatedPath
    }

    private func nextPosition(from: PathEntry, path: [PathEntry]? = nil) -> PathEntry? {
        guard let exitDirection = edges(for: from.position)
            .filter ({ $0.1 == .on })
            .first (where: { $0.0 != from.entryDirection }) else {
                return nil
            }

        let newPosition = exitDirection.0.offset + from.position

        if let path, path.map({ $0.position }).contains(newPosition) {
            return nil
        }

        return PathEntry(position: newPosition, entryDirection: exitDirection.0.inverse)
    }

    var hasSmallLoop: Bool {
        var seen = [Bool](repeating: false, count: width * height)
        for y in 0 ..< height {
            for x in 0 ..< width {
                let coord = Vector(x: x, y: y)
                let index  = indexFor(coord)

                if seen[index] == false && edges(for: coord).count(where: { $0.1 == .on }) == 2 {
                    let startPosition = PathEntry(position: coord, entryDirection: edges(for: coord).first { $0.1 == .on }!.0)
                    var length = 1
                    var position = startPosition
                    seen[index] = true
                    while let nextPosition = nextPosition(from: position) {
                        length += 1
                        position = nextPosition

                        if position.position == startPosition.position {
                            return length < expectedCircuitCount
                        }

                        let nextIndex = indexFor(nextPosition.position)
                        if seen[nextIndex] { break }
                        seen[nextIndex] = true
                    }
                }
            }

        }

        return false
//        for cell with exactly 2 `on` sides, where !seen[c]:
//                walk along `on` edges from c, marking cells as seen,
//                until you reach a cell with fewer than 2 `on` sides (an open end) or get back to c
//                if you got back to c and the walk length < expectedCircuitCount → return true
//            return false
//        }
    }
}
