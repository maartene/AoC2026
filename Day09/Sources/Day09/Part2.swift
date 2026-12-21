//
//  Part2.swift
//  Day09
//
//  Created by Maarten Engels on 11/12/2026.
//

import Shared

func tracePathThrough(_ matrix: Matrix<Character>) -> Matrix<Character>?  {
    var board = try! Board(matrix)
    do {
        try board.repairBoard()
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
    private(set) var unionFind: UnionFind
    private(set) var isComplete: Bool = false

    init(_ matrix: Matrix<Character>) throws {
        self.height = matrix.height
        self.width = matrix.width

        horizontals = Array(repeating: .unknown, count: width * height)
        verticals = Array(repeating: .unknown, count: width * height)

        expectedCircuitCount = width * height - matrix.count { $0 == "#" }

        unionFind = UnionFind(count: width * height)

        try interpretMatrix(matrix)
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
        case contradition
        case smallLoop
    }

    mutating func repairBoard() throws(BoardError) {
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
                                try setEdge(coord, edge.0, to: .off)
                                changeCount = changeCount! + 1
                            }
                        }
                    }

                    if offCount == 2 {
                        for edge in edges {
                            if edge.1 == .unknown {
                                try setEdge(coord, edge.0, to: .on)
                                changeCount = changeCount! + 1
                            }
                        }
                    }
                }
            }
        }
    }

    subscript(coord: Vector, direction: Connection) -> EdgeState {
        get {
            edge(direction, for: coord)
        }
    }

    mutating func setEdge(_ coord: Vector, _ direction: Connection, to state: EdgeState) throws(BoardError) {
        let current = self[coord, direction]

        guard current != state else {
            return
        }

        guard current == .unknown else {
            throw BoardError.contradition
        }

        if state == .on {
            let a = indexFor(coord), b = indexFor(coord + direction.offset)
            if unionFind.find(a) == unionFind.find(b) {
                guard unionFind.setSize(of: a) == expectedCircuitCount else {
                    throw BoardError.smallLoop
                }  // small loop
                isComplete = true                                                          // the full loop
            }
            _ = unionFind.union(a, b)
        }

        switch direction {
        case .north:
            if coord.y > 0 {
                verticals[indexFor(coord + Vector(x: 0, y: -1))] = state
            }
        case .east:
            if coord.x < width - 1 {
                horizontals[indexFor(coord)] = state
            }
        case .south:
            if coord.y < height - 1 {
                verticals[indexFor(coord)] = state
            }
        case .west:
            if coord.x > 0 {
                horizontals[indexFor(coord + .left)] = state
            }
        }
    }

    private mutating func interpretMatrix(_ matrix: Matrix<Character>) throws(BoardError) {
        for y in 0 ..< height {
            for x in 0 ..< width {
                let coord = Vector(x: x, y: y)
                let circuit = matrix[coord]

                if circuit != "." {
                    for connection in circuit.connections {
                        try setEdge(coord, connection, to: .on)

                    }
                    for connection in circuit.blocks {
                        try setEdge(coord, connection, to: .off)
                    }
                }
            }
        }
    }

    var firstPositionWithOneOn: Vector? {
        for y in 0 ..< height {
            for x in 0 ..< width {
                let coord = Vector(x: x, y: y)
                if edges(for: coord).count(where: { $0.1 == .on } ) == 1 {
                    return coord
                }
            }
        }
        return nil
    }
}
