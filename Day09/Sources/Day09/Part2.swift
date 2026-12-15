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
        if step % 1_000 == 0 {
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
                    updatedBoard = repairBoard(updatedBoard)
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


extension Matrix {
    func onBoard(_ coord: Vector) -> Bool {
        coord.x >= 0 && coord.x < width &&
        coord.y >= 0 && coord.y < height
    }
}
