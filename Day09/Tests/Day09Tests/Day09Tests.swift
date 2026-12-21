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
    let board1 =
        """
        F-7#F7
        L.....
        F..JF.
        L..7..
        F.....
        L-J#LJ
        """

    let board2 =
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

        #expect(part2(board2) == 2_663_193)
    }

    @Test
    func
        `after creating a new board based on a matrix of characters the values can be retrieved`() throws
    {
        let matrix = Matrix(convertInputToMatrixOfCharacters(board1))

        let board = try Board(matrix)

        #expect(board.toMatrix == matrix)
    }

    @Test func `for a cell in the board, the state of the edges can be determined`() throws {
        let matrix = Matrix(convertInputToMatrixOfCharacters(board1))

        let board = try Board(matrix)

        #expect(board.edge(.east, for: .zero) == .on)
        #expect(board.edge(.north, for: .zero) == .off)
        #expect(board.edge(.south, for: .zero) == .on)
        #expect(board.edge(.west, for: .zero) == .off)

        #expect(board.edge(.east, for: Vector(x: 1, y: 0)) == .on)
        #expect(board.edge(.north, for: Vector(x: 1, y: 0)) == .off)
        #expect(board.edge(.south, for: Vector(x: 1, y: 0)) == .off)
        #expect(board.edge(.west, for: Vector(x: 1, y: 0)) == .on)

    }

    @Test func `the edges around a . cell are all unknown`() throws {
        let input =
            """
            F.7
            ...
            ...
            ...
            L.J
            """
        let matrix = Matrix(convertInputToMatrixOfCharacters(input))

        let board = try Board(matrix)

        #expect(board.edge(.east, for: Vector(x: 1, y: 2)) == .unknown)
        #expect(board.edge(.north, for: Vector(x: 1, y: 2)) == .unknown)
        #expect(board.edge(.south, for: Vector(x: 1, y: 2)) == .unknown)
        #expect(board.edge(.west, for: Vector(x: 1, y: 2)) == .unknown)
    }

    @Test func `but sometimes edges are known around . cells`() throws {
        let input =
            """
            F.7
            ...
            ...
            |..
            L.J
            """
        let matrix = Matrix(convertInputToMatrixOfCharacters(input))

        let board = try Board(matrix)

        #expect(board.edge(.south, for: Vector(x: 0, y: 2)) == .on)
        #expect(board.edge(.north, for: Vector(x: 1, y: 3)) == .unknown)
        #expect(board.edge(.south, for: Vector(x: 1, y: 3)) == .unknown)
        #expect(board.edge(.west, for: Vector(x: 1, y: 3)) == .off)
    }

    @Test func `repair a board (different implementation of part 1`() throws {
        let boardInput =
            """
            ...#..
            ......
            F...F.
            L..7..
            ......
            ...#..
            """

        let boardMatrix = Matrix(convertInputToMatrixOfCharacters(boardInput))
        var board = try Board(boardMatrix)

        try board.repairBoard()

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

        #expect(board.toMatrix == expectedBoardMatrix)
    }

    @Test func `repair a larger board (different implementation of part 1`() throws {
        let boardInput =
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

        let boardMatrix = Matrix(convertInputToMatrixOfCharacters(boardInput))
        var board = try Board(boardMatrix)

        try board.repairBoard()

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

        #expect(board.toMatrix == expectedBoardMatrix)
    }

    @Test func `the time to print the larger example takes 1853455`() throws {
        let boardInput =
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

        let boardMatrix = Matrix(convertInputToMatrixOfCharacters(boardInput))
        var board = try Board(boardMatrix)

        try board.repairBoard()

        #expect(timeToPrint(board.toMatrix) == 1_853_455)
    }

    @Test func `board with a small loop`() throws {
        let input =
        """
        F7...
        LJ...
        """

        let error = #expect(throws: Board.BoardError.self) {
            _ = try Board(Matrix(convertInputToMatrixOfCharacters(input)))
        }

        #expect(error == .smallLoop)
    }

    @Test func `board without a small loop`() throws {
        let input =
        """
        F7
        LJ
        """

        let board = try Board(Matrix(convertInputToMatrixOfCharacters(input)))

        #expect(board.isComplete == true)
    }
}
