//
//  Part2.swift
//  Day09
//
//  Created by Maarten Engels on 11/12/2026.
//

import Shared

func tracePathThrough(_ board: Matrix<Character>, expectedCircuitCount: Int) -> Matrix<Character>?  {

    var step = 0
    var pruneCountFromRepair = 0
    var pruneFromTrace = 0

    return inner(board, expectedCircuitCount: expectedCircuitCount)

    func inner(_ board: Matrix<Character>, expectedCircuitCount: Int, depth: Int = 0) -> Matrix<Character>? {
        step += 1

        let (repairedBoard, changedCells, ends) = repairBoard2(board, expectedCircuitCount: expectedCircuitCount)

        let unknowns = unknowns(repairedBoard)

        if step % 1000 == 0 {
            print(step, depth, pruneFromTrace, pruneCountFromRepair, unknowns.count)
        }

        guard changedCells.allSatisfy({
            hasSmallLoop(repairedBoard, startPosition: $0, expectedCircuitCount: expectedCircuitCount) == false
        }) else {
            pruneCountFromRepair += 1
            return nil
        }

        let unknownOptions = unknowns.map { unknown in
            (unknown, possibleValuesFor2(unknown, in: repairedBoard, ends: ends, totalCells: expectedCircuitCount - 1))
        }.sorted {
            $0.1.count < $1.1.count
        }

        if unknownOptions.contains(where: { $0.1.isEmpty }) {
            return nil
        }

        if unknowns.isEmpty {
            return isSingleLoop(repairedBoard, expectedCircuitCount: expectedCircuitCount) ? repairedBoard : nil
        }

        let cell = unknownOptions.first!

        for option in cell.1 {
            var updatedBoard = repairedBoard
            updatedBoard.changeValue(at: cell.0, to: option)

            if hasSmallLoop(updatedBoard, startPosition: cell.0, expectedCircuitCount: expectedCircuitCount) {
                pruneFromTrace += 1
            } else if let solved = inner(updatedBoard, expectedCircuitCount: expectedCircuitCount, depth: depth + 1) {
                return solved
            }
        }

        return nil
    }
}

struct SegmentEnd: Equatable {
    let otherEnd: Vector
    let length: Int      // number of cells in the segment
}

func hasSmallLoop(_ board: Matrix<Character>, startPosition: Vector, expectedCircuitCount: Int) -> Bool {
    var previousPosition: Vector? = nil
    var maybeCurrentPosition: Vector? = startPosition
    var visited = Set([startPosition])

    while let currentPosition = maybeCurrentPosition {
        let currentCircuit = board[currentPosition]
        visited.insert(currentPosition)

        if let nextPosition = nextPosition(previousPosition: previousPosition, currentPosition: currentPosition, connector: currentCircuit) {
            if visited.contains(nextPosition) {
                return visited.count < expectedCircuitCount - 1
            }
            previousPosition = currentPosition
            maybeCurrentPosition = nextPosition
        } else {
            maybeCurrentPosition = nil
        }
    }

    return false
}

func isSingleLoop(_ board: Matrix<Character>, expectedCircuitCount: Int) -> Bool {
    let path = followPath(in: board)
    return pathIsComplete(path) && path.count == expectedCircuitCount
}

extension Matrix {
    func onBoard(_ coord: Vector) -> Bool {
        coord.x >= 0 && coord.x < width &&
        coord.y >= 0 && coord.y < height
    }
}

func boardToEndsMap(_ board: Matrix<Character>) -> [Vector: SegmentEnd] {
    var circuitCoordinates = Set(board.filter { $0 != "#" && $0 != "." })

    var result = [Vector: SegmentEnd]()

    while circuitCoordinates.isEmpty == false {
        let startCoordinate = circuitCoordinates.removeFirst()

        let (head, tail, cells) = makeLineSegment(startingAt: startCoordinate, in: board)
        result[head] = SegmentEnd(otherEnd: tail, length: cells.count)
        result[tail] = SegmentEnd(otherEnd: head, length: cells.count)

        for cell in cells {
            circuitCoordinates.remove(cell)
        }
    }

    return result

}

func makeLineSegment(startingAt: Vector, in board: Matrix<Character>) -> (Vector, Vector, Set<Vector>) {
    var cells = Set([startingAt])

    var head = startingAt
    var tail = startingAt

    let currentCircuit = board[startingAt]
    let currentCircuitEnds = Array(currentCircuit.connections.map { $0.offset + startingAt } )

    // follow the head
    var previousPosition = startingAt
    var currentPosition = currentCircuitEnds[0]
    var headCircuit = board[currentPosition]
    if board[currentPosition] != "." {
        head = currentPosition
    }
    while let nextPosition = nextPosition(previousPosition: previousPosition, currentPosition: currentPosition, connector: headCircuit), board.onBoard(nextPosition) {
        cells.insert(currentPosition)
        previousPosition = currentPosition
        currentPosition = nextPosition
        headCircuit = board[currentPosition]

        if board[currentPosition] != "." {
            head = currentPosition
        }

        if currentPosition == startingAt {
            break
        }
    }

    // follow the tail
    previousPosition = startingAt
    currentPosition = currentCircuitEnds[1]
    var tailCircuit = board[currentPosition]
    if board[currentPosition] != "." {
        tail = currentPosition
    }
    while let nextPosition = nextPosition(previousPosition: previousPosition, currentPosition: currentPosition, connector: tailCircuit), board.onBoard(nextPosition) {
        cells.insert(currentPosition)
        previousPosition = currentPosition
        currentPosition = nextPosition
        tailCircuit = board[currentPosition]

        if board[currentPosition] != "." {
            tail = currentPosition
        }

        if currentPosition == startingAt {
            break
        }
    }

    return (head, tail, cells)

}

func repairBoard2(_ board: Matrix<Character>, expectedCircuitCount: Int) -> (Matrix<Character>, Set<Vector>, [Vector: SegmentEnd]) {
    var repairedBoard = board
    var ends = boardToEndsMap(board)
    var unknownsRemaining = unknowns(repairedBoard)
    var unknownCount = Int.max

    var changedCells = Set<Vector>()

    while unknownsRemaining.count < unknownCount {
        unknownCount = unknownsRemaining.count

        for unknown in unknownsRemaining {
            let possibleValues = possibleValuesFor2(unknown, in: repairedBoard, ends: ends, totalCells: expectedCircuitCount - 1)
            if possibleValues.count == 1 {
                repairedBoard.changeValue(at: unknown, to: possibleValues[0])
                let (head, tail, cells) = makeLineSegment(startingAt: unknown, in: repairedBoard)
                ends[head] = SegmentEnd(otherEnd: tail, length: cells.count)
                ends[tail] = SegmentEnd(otherEnd: head, length: cells.count)
                changedCells.insert(unknown)
            }
        }

        unknownsRemaining = unknowns(repairedBoard)
    }

    return (repairedBoard, changedCells, ends)
}

func possibleValuesFor2(_ coord: Vector, in board: Matrix<Character>,  ends: [Vector: SegmentEnd], totalCells: Int) -> [Character] {
    var result = [Character]()

    let potentialCircuits: [Character] = [
        "|", "-", "J", "7", "F", "L",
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

        let neighbours = potentialCircuit.connections.map { coord + $0.offset }
            let (a, b) = (neighbours[0], neighbours[1])
            if let endA = ends[a], endA.otherEnd == b, endA.length + 1 < totalCells {
                continue   // would close a loop that doesn't cover the whole board
            }

        if hasConnectingExits && blocksExits {
            result.append(potentialCircuit)
        }
    }

    return result
}
