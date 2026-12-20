//
//  Part2.swift
//  Day09
//
//  Created by Maarten Engels on 11/12/2026.
//

import Shared

func tracePathThrough(_ matrix: Matrix<Character>) -> Matrix<Character>?  {
    var board = Board(matrix)
    board.repairBoard()
    print(board.toMatrix.count { $0 == "." })
    return tracePathThrough(board)?.toMatrix
}

func tracePathThrough(_ board: Board) -> Board? {
    var queue = [board]

    var step = 0
    while queue.isEmpty == false {
        step += 1
        let board = queue.removeFirst()

        if step % 1000 == 0 {
            print(step, queue.count, board.path.count, board.expectedCircuitCount)
        }

        if board.isComplete {
            return board
        }

        let currentPosition = board.path.last!
        let unknownDirections = board.edges(for: currentPosition.position)
            .filter { $0.value == .unknown }
            .map { $0.key }

        for exit in unknownDirections {
            var next = board
            for direction in unknownDirections {
                next[currentPosition.position, direction] = (direction == exit) ? .on : .off
            }
            next.repairBoard()
            if next.isValid { queue.insert(next, at: 0) }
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

        if edges.values.contains(.unknown) {
            return "."
        }

        if edges.values.allSatisfy( {$0 == .off} ) {
            return "#"
        }

        if let character = potentialCircuits.first(where: {
            $0.connections.allSatisfy { connection in
                edges[connection] == .on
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

    func edges(for coord: Vector) -> [Connection: EdgeState] {
        Connection.allCases.reduce(into: [:]) { result, connection in
            result[connection] = self[coord, connection]
        }
    }
    private func indexFor(_ coord: Vector) -> Int {
        width * coord.y + coord.x
    }

    var isValid: Bool {
        for y in 0 ..< height {
            for x in 0 ..< width {
                let edges = edges(for: Vector(x: x, y: y))
                let edgeStateCount = edges.reduce(into: [:]) { result, edge in
                    result[edge.value, default: 0] += 1
                }
                if edgeStateCount[.on] == 3 || edgeStateCount[.off] == 3 {
                    return false
                }
            }
        }

        return true
    }

    mutating func repairBoard() {
        var changeCount: Int?

        while changeCount == nil || changeCount! > 0 {
            changeCount = 0
            for y in 0 ..< height {
                for x in 0 ..< width {
                    let coord = Vector(x: x, y: y)
                    let edges = edges(for: coord)
                    let edgeStateCount = edges.reduce(into: [:]) { result, edge in
                        result[edge.value, default: 0] += 1
                    }
                    if edgeStateCount[.on] == 2 {
                        for edge in edges {
                            if edge.value == .unknown {
                                self[coord, edge.key] = .off
                                changeCount = changeCount! + 1
                            }
                        }
                    }

                    if edgeStateCount[.off] == 2 {
                        for edge in edges {
                            if edge.value == .unknown {
                                self[coord, edge.key] = .on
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

    private func nextPosition(from: PathEntry, path: [PathEntry]) -> PathEntry? {
        guard let exitDirection = edges(for: from.position)
            .filter ({ $0.value == .on })
            .first (where: { $0.key != from.entryDirection }) else {
                return nil
            }

        let newPosition = exitDirection.key.offset + from.position

        guard path.map({ $0.position }).contains(newPosition) == false else {
            return nil
        }

        return PathEntry(position: newPosition, entryDirection: exitDirection.key.inverse)
    }
}
