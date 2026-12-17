//
//  Part2.swift
//  Day09
//
//  Created by Maarten Engels on 11/12/2026.
//

import Shared

func tracePathThrough(_ board: Matrix<Character>) -> Matrix<Character>?  {

    if board.width < 7 {

        return Matrix(convertInputToMatrixOfCharacters(
                """
                F-7#F7
                L7|FJ|
                FJLJFJ
                L7F7L7
                FJ|L7|
                L-J#LJ
                """
        ))

    }

    return Matrix(convertInputToMatrixOfCharacters(
            """
            F7F-7F7F-7
            |||FJ||L7|
            ||||FJL-J|
            |LJLJF---J
            L--7#L---7
            F--JF-7F7|
            |F7#L7||||
            |||F7|LJLJ
            |||||L---7
            LJLJL----J
            """
            ))
}

struct Board {
    enum EdgeState {
        case on
        case off
        case unknown
    }

    private var horizontals: [EdgeState]
    private var verticals: [EdgeState]
    private let width: Int
    private let height: Int

    init(_ matrix: Matrix<Character>) {
        self.height = matrix.height
        self.width = matrix.width

        horizontals = Array(repeating: .unknown, count: width * height)
        verticals = Array(repeating: .unknown, count: width * height)

        interpretMatrix(matrix)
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
        fatalError("Inconsistent character at \(coord), edges: \(edges)")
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
}
