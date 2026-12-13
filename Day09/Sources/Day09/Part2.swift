//
//  Part2.swift
//  Day09
//
//  Created by Maarten Engels on 11/12/2026.
//

import Shared

let potentialCircuits: [Character] = [
    "|", "-", "J", "7", "F", "L"
]

func tracePathThrough(_ board: Matrix<Character>) -> Matrix<Character> {
    let startingLinesegments = lineSegmentsInBoard(board)

    var queue = [startingLinesegments]

    let expectedNumberOfCircuits = board.count { $0 != "#" }

    while queue.isEmpty {
        var linesegments = queue.removeFirst()

        if linesegments.count == 1 && linesegments.map( { $0.count } ).reduce(0, +) == expectedNumberOfCircuits {
            return lineSegmentsToBoard(linesegments, baseboard: board)
        }

        
    }

    return board

}


struct Linesegment: Hashable, Equatable {
    let coordinates: [Vector: Character]
    let endpoints: Set<Vector>

    var count: Int {
        coordinates.count
    }

    static func make(startPosition: Vector, in board: Matrix<Character>) -> Linesegment? {
        var queue = [startPosition]
        var visited = [Vector: Character]()

        while queue.isEmpty == false {
            let currentCell = queue.removeFirst()

            let currentCellCircuit = board[currentCell]
            if currentCellCircuit != "." {
                let growCells = currentCellCircuit.connections
                    .map { $0.offset + currentCell }
                    .filter { board.onBoard($0) }
                    .filter { potentialConnectingCell in
                        let potentialConnectingCellCircuit = board[potentialConnectingCell]
                        return potentialConnectingCellCircuit == "." ||
                        potentialConnectingCellCircuit.connections
                            .map { $0.offset + potentialConnectingCell }
                            .contains(currentCell)
                    }

                for growCell in growCells where visited.keys.contains(growCell) == false {
                    visited[growCell] = board[growCell]
                    queue.append(growCell)
                }
            }
        }

        let outerEdges = Set(visited.filter {
            board[$0.key] == "."
        }.map { $0.key })

        return Linesegment(coordinates: visited, endpoints: outerEdges)
    }

    var circuitCoordinates: [Vector: Character] {
        coordinates.filter { $0.value != "." }
    }

    var endCircuits: Set<Vector> {
        let result = circuitCoordinates.filter { coordinate in
            let connectingCoordinates = coordinate.value.connections.map {
                coordinate.key + $0.offset
            }

            return connectingCoordinates.contains { connectingCoordinate in
                endpoints.contains(connectingCoordinate)
            }
        }
        return Set(result.keys)
    }
}

func tryMergelineSegments(_ linesegments: Set<Linesegment>) -> Set<Linesegment> {
    var linesegmentsToCheck = linesegments

    var result = Set<Linesegment>()
    for var ls1 in linesegments {
        for ls2 in linesegments where ls1 != ls2 {
            if let mergedLinesegment = tryMergeLinesegments(ls1, ls2) {
                ls1 = mergedLinesegment
            } else {
                result.insert(ls2)
            }
        }
        result.insert(ls1)
    }

    return result
}

func tryMergeLinesegments(_ ls1: Linesegment, _ ls2: Linesegment) -> Linesegment? {
    guard let overlappingEndpoint  = ls1.endpoints.first(where: { ls2.endpoints.contains($0) }) else {
        return nil
    }

    let circuit = potentialCircuits.first { potentialCircuit in
        let connectingCoordinates = potentialCircuit.connections.map { $0.offset + overlappingEndpoint }
        if connectingCoordinates.count != 2 {
            return false
        }
        return ls1.endCircuits.contains(connectingCoordinates[0]) && ls2.endCircuits.contains(connectingCoordinates[1]) ||
        ls1.endCircuits.contains(connectingCoordinates[1]) && ls2.endCircuits.contains(connectingCoordinates[0])
    }

    guard let circuit else {
        return nil
    }

    var coordinates = ls1.coordinates.merging(ls2.coordinates, uniquingKeysWith: { _, c2 in c2 })
    coordinates[overlappingEndpoint] = circuit
    let endpoints = coordinates.filter { $0.value == "." }
        .map { $0.key }

    return Linesegment(coordinates: coordinates, endpoints: Set(endpoints))
}

func lineSegmentsInBoard(_ board: Matrix<Character>) -> Set<Linesegment> {
    var circuits = board.filter { $0 != "." && $0 != "#" }

    var result = Set<Linesegment>()
    while circuits.isEmpty == false {
        let startCircuit = circuits.removeFirst()
        let linesegment = Linesegment.make(startPosition: startCircuit, in: board)!
        circuits.removeAll(where: { linesegment.circuitCoordinates.keys.contains($0) })
        result.insert(linesegment)
    }

    return result
}

func lineSegmentsToBoard(_ linesegments: Set<Linesegment>, baseboard: Matrix<Character>) -> Matrix<Character> {
    var result = baseboard

    for linesegment in linesegments {
        for coordinate in linesegment.circuitCoordinates {
            result.changeValue(at: coordinate.key, to: coordinate.value)
        }
    }

    return result
}

extension Matrix {
    func onBoard(_ coord: Vector) -> Bool {
        coord.x >= 0 && coord.x < width &&
        coord.y >= 0 && coord.y < height
    }
}
