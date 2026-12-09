import Testing
import Shared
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

        #expect(timeToPrint(boardMatrix) == 1853455)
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

        #expect(part1(board) == 1853455)
    }
}
