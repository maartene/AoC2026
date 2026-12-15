import Shared
import Testing

@testable import Day09

@Suite struct Day09FirstStarTests {
    @Test func `tiny board that takes 50104 to print`() {
        let board =
            """
            F-7
            |#|
            L-J
            """

        let boardMatrix = Matrix(convertInputToMatrixOfCharacters(board))

        #expect(timeToPrint(boardMatrix) == 50104)
    }

    @Test func `larger board that takes 1853455 to print`() {
        let board =
            """
            F7F-.....7
            |||F..|L..
            ..||FJL-..
            ...LJF-..J
            L..7#L..-7
            F..JF-.F7|
            |F7#L..|||
            |||F...JLJ
            ||||..---7
            LJLJL----J
            """

        let boardMatrix = Matrix(convertInputToMatrixOfCharacters(board))

        #expect(timeToPrint(boardMatrix) == 1_853_455)
    }

    @Test func `repair a board 1`() {
        let board =
            """
            ..
            ..
            """

        let boardMatrix = Matrix(convertInputToMatrixOfCharacters(board))

        let repairedBoard = repairBoard(boardMatrix)

        let expectedBoard =
            """
            F7
            LJ
            """

        let expectedBoardMatrix = Matrix(convertInputToMatrixOfCharacters(expectedBoard))

        #expect(repairedBoard == expectedBoardMatrix)
    }

    @Test func `repair a board 2`() {
        let board =
            """
            ...
            .#.
            ...
            """

        let boardMatrix = Matrix(convertInputToMatrixOfCharacters(board))

        let repairedBoard = repairBoard(boardMatrix)

        let expectedBoard =
            """
            F-7
            |#|
            L-J
            """

        let expectedBoardMatrix = Matrix(convertInputToMatrixOfCharacters(expectedBoard))

        #expect(repairedBoard == expectedBoardMatrix)
    }

    @Test func `repair a board 3`() {
        let board =
            """
            ...#..
            ......
            F...F.
            L..7..
            ......
            ...#..
            """

        let boardMatrix = Matrix(convertInputToMatrixOfCharacters(board))

        let repairedBoard = repairBoard(boardMatrix)

        let expectedBoard =
            """
            F-7#F7
            L.....
            F..JF.
            L..7..
            F.....
            L-J#LJ
            """

        let expectedBoardMatrix = Matrix(convertInputToMatrixOfCharacters(expectedBoard))

        #expect(repairedBoard == expectedBoardMatrix)
    }

    @Test func `repair a board 4`() {
        let board =
            """
            ..........
            .|.F..|...
            ..|....-..
            ...L.F-..J
            L...#...-.
            .....-...|
            ..7#L..|..
            |.........
            ..||..-.-.
            ..........
            """

        let boardMatrix = Matrix(convertInputToMatrixOfCharacters(board))

        let repairedBoard = repairBoard(boardMatrix)

        let expectedBoard =
            """
            F7F-.....7
            |||F..|L..
            ..||FJL-..
            ...LJF-..J
            L..7#L..-7
            F..JF-.F7|
            |F7#L..|||
            |||F...JLJ
            ||||..---7
            LJLJL----J
            """

        let expectedBoardMatrix = Matrix(convertInputToMatrixOfCharacters(expectedBoard))

        #expect(repairedBoard == expectedBoardMatrix)
    }

    @Test func `the time to print the larger example takes 1853455`() {
        let board =
            """
            ..........
            .|.F..|...
            ..|....-..
            ...L.F-..J
            L...#...-.
            .....-...|
            ..7#L..|..
            |.........
            ..||..-.-.
            ..........
            """

        #expect(part1(board) == 1_853_455)
    }
}

@Suite struct Day09SecondStarTests {
    @Test func `follow a L`() {
        let previousPosition = Vector(x: 6, y: 5)
        let currentPosition = Vector(x: 5, y: 5)

        #expect(
            nextPosition(
                previousPosition: previousPosition, currentPosition: currentPosition, connector: "L"
            ) == Vector(x: 5, y: 4))
    }

    @Test func `follow a simple path`() {
        let board =
            """
            F-7
            |.J
            |.7
            L-J
            """

        let boardMatrix = Matrix(convertInputToMatrixOfCharacters(board))
        let path = followPath(in: boardMatrix)

        printPath(path, in: boardMatrix)

        #expect(pathIsComplete(path) == false)
    }

    @Test func `follow a more complex path`() {
        let board =
            """
            F-7#F7
            L7|FJ|
            FJLJFJ
            L7F7L7
            FJ|L7|
            L-J#LJ
            """

        let boardMatrix = Matrix(convertInputToMatrixOfCharacters(board))
        let path = followPath(in: boardMatrix)

        printPath(path, in: boardMatrix)

        #expect(pathIsComplete(path))
    }

    @Test func `follow a small map`() {
        let board =
            """
            F-7
            |.J
            |.7
            L-J
            """

        let boardMatrix = Matrix(convertInputToMatrixOfCharacters(board))

        let expectedPathCount = 1 + boardMatrix.count { $0 != "#" }
        _ = tracePathThrough(boardMatrix, expectedCircuitCount: expectedPathCount)
    }

    @Test func `trace path through board 2`() {
        let board =
            """
            F-7#F7
            L.....
            F..JF.
            L..7..
            F.....
            L-J#LJ
            """

        let boardMatrix = Matrix(convertInputToMatrixOfCharacters(board))

        let expectedPathCount = 1 + boardMatrix.count { $0 != "#" }
        let tracedBoard = tracePathThrough(boardMatrix, expectedCircuitCount: expectedPathCount)

        let expectedBoard =
            """
            F-7#F7
            L7|FJ|
            FJLJFJ
            L7F7L7
            FJ|L7|
            L-J#LJ
            """

        let expectedBoardMatrix = Matrix(convertInputToMatrixOfCharacters(expectedBoard))

        #expect(tracedBoard == expectedBoardMatrix)
    }

    @Test func `trace path through board 3`() {
        let board =
            """
            F7F-.....7
            |||F..|L..
            ..||FJL-..
            ...LJF-..J
            L..7#L..-7
            F..JF-.F7|
            |F7#L..|||
            |||F...JLJ
            ||||..---7
            LJLJL----J
            """

        let boardMatrix = Matrix(convertInputToMatrixOfCharacters(board))

        let expectedPathCount = 1 + boardMatrix.count { $0 != "#" }
        let tracedBoard = tracePathThrough(boardMatrix, expectedCircuitCount: expectedPathCount)

        let expectedBoard =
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

        let expectedBoardMatrix = Matrix(convertInputToMatrixOfCharacters(expectedBoard))

        #expect(tracedBoard == expectedBoardMatrix)
    }

    @Test func `part 2 for first example board`() {
        let board =
            """
            ...#..
            ......
            F...F.
            L..7..
            ......
            ...#..
            """

        #expect(part2(board) == 662985)
    }

    @Test func `part 2 for second example board`() {
        let board =
            """
            F7F-.....7
            |||F..|L..
            ..||FJL-..
            ...LJF-..J
            L..7#L..-7
            F..JF-.F7|
            |F7#L..|||
            |||F...JLJ
            ||||..---7
            LJLJL----J
            """

        #expect(part2(board) == 2_663_193)
    }

    @Test func `early look detection`() {
        let board =
          """
          F7..
          LJ..
          """

        let boardMatrix = Matrix(convertInputToMatrixOfCharacters(board))

        #expect(hasSmallLoop(boardMatrix, startPosition: .zero, expectedCircuitCount: 8))
    }

    @Test func `create a simple endpoint map`() {
        let board =
          """
          F..7
          LJ.J
          """

        let boardMatrix = Matrix(convertInputToMatrixOfCharacters(board))

        let expectedEndMap = [
            Vector.zero: SegmentEnd(otherEnd: Vector(x: 1, y: 1), length: 3),
            Vector(x: 1, y: 1): SegmentEnd(otherEnd: .zero, length: 3),
            Vector(x: 3, y: 0): SegmentEnd(otherEnd: Vector(x: 3, y: 1), length: 2),
            Vector(x: 3, y: 1): SegmentEnd(otherEnd: Vector(x: 3, y: 0), length: 2),
        ]

        #expect(boardToEndsMap(boardMatrix) == expectedEndMap)
    }

    @Test func `possible values for 1,1 should no longer contain J`() {
        let board =
          """
          F7..
          L...
          """

        let boardMatrix = Matrix(convertInputToMatrixOfCharacters(board))

        let ends = boardToEndsMap(boardMatrix)
        let possibleFor1_1 = possibleValuesFor2(Vector(x: 1, y: 1), in: boardMatrix, ends: ends, totalCells: 8)

        #expect(possibleFor1_1 == [])
    }
}

