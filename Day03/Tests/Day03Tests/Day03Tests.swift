import Testing
@testable import Day03

@Suite struct Day03FirstStarTests {
    @Test func `a map without any trees, does not contain any squares`() {
        let map =
        """
        .......
        .......
        .......
        .......
        """

        #expect(countSquares(in: map) == 0)
    }

    @Test func `a map with only one square`() {
        let map =
        """
        .......
        .#...#.
        .......
        .......
        .......
        .#...#.
        """

        #expect(countSquares(in: map) == 1)
    }

    @Test func `a map with trees without any squares`() {
        let map =
        """
        .......
        .#.....
        .......
        .......
        ....#..
        .#...#.
        """

        #expect(countSquares(in: map) == 0)
    }

    @Test func `a map with two squares`() {
        let map =
        """
        .##..
        .##.#
        .....
        #.##.
        ..##.
        """

        #expect(countSquares(in: map) == 2)
    }
}

@Suite struct Day03SecondStarTests {

    @Test(arguments: [
        """
        #...#
        .....
        #....
        .....
        #...#
        """,
        """
        .#...
        ....#
        .....
        #....
        ...#.
        """,
        """
        ..#..
        .....
        #...#
        .....
        ..#..
        """,
        """
        ....#..
        .......
        #......
        .......
        ......#
        .......
        ..#....
        """
    ]) func `these have one square`(map: String) {
        #expect(countSquaresRotated(in: map) == 1)
    }

    @Test(arguments: [
        """
        #..#..#
        .......
        .......
        #..#..#
        .......
        .......
        #..#..#
        """,
        """
        ..#....
        ....#..
        .#....#
        ...#...
        #....#.
        ..#....
        ....#..
        """
    ]) func `these have six squares`(map: String) {
        #expect(countSquaresRotated(in: map) == 6)
    }

    @Test func `five squares`() {
        let map =
        """
        #.###
        .##.#
        ##.##
        .#.#.
        .##.#
        """

        #expect(countSquaresRotated(in: map) == 5)
    }
}
