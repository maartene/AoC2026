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
}
