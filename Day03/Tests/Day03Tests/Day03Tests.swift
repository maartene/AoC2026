import Testing
@testable import Day03

@Test func example() async throws {
    // Write your test here and use APIs like `#expect(...)` to check expected conditions.
    // Swift Testing Documentation
    // https://developer.apple.com/documentation/testing
}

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
