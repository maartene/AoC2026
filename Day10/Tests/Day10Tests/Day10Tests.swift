import Testing
import Shared
@testable import Day10

let exampleInput =
"""
###################
#@#...#@....#@....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

#########################
#@..#.#@....#@..#.#@....#
#.###.#.#####.#.#.#####.#
#.....#.#...#.#.#.#.#...#
#####.#.#.###.###.#.#.###
#....S#....S#....S#....S#
#########################

#########################
#@..#...#@....#.#@......#
#.#.#.#.#.#####.#.#.#####
#.#...#.#.#.....#.#.....#
#.#######.#.###.#.#####.#
#...#...#.#...#.#.#...#.#
#.#.#.###.###.#.#.###.#.#
#.#....S#.....#S#...#..S#
#########################
"""

@Suite struct Day10FirstStarTests {
    @Test func `the minimum emount of instructions to be sent for the example input is 48384`() {
        #expect(minimumInstructionsMultipliedForRegions(in: exampleInput) == 48384)
    }
}

@Suite struct Day10SecondStarTests {
    @Test func `minimum number of broadcast instructions for region 1 should be 21`() throws {
        let input =
        """
        ###################
        #@#...#@....#@....#
        #.#.#.#.###.#.#####
        #...#.#.#.#.#.#...#
        #.#####.#.#.#.#.#.#
        #....S#...#S#...#S#
        ###################
        """

        let region = try #require(inputToRegions(input).first)

        #expect(minimumBroadcastInstructionsCountForRegion(region) == 21)
    }

    @Test func `minimum number of broadcast instructions example input`() throws {
        #expect(minimumBroadcastInstructionsCountMultipliedForRegions(in: exampleInput) == 11424)
    }
}