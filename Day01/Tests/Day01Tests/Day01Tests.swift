import Testing
@testable import Day01

let testInput =
"""
57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76
"""

@Suite struct Day01FirstStarTests {
    @Test func `multiplying the three most common IDs for the example input should return 186276`() {
        #expect(part1(testInput) == 186276)
    }

    @Test func `multiplying the three most common IDs for the actual input should return 183804900`() {
        #expect(part1(input) == 183804900)
    }
}

@Suite struct Day01SecondStarTests {
    let testInput =
    """
    57
    57
    55
    57
    76
    78
    57
    45
    43
    78
    43
    76
    43
    78
    57
    45
    57
    76
    43
    43
    76
    """

    @Test func `multiplying the three least common IDs for the example input should return 193050`() {
        #expect(part2(testInput) == 193050)
    }

    @Test func `multiplying the three least common IDs for the actual input should return 205555632`() {
        #expect(part2(input) == 205555632)
    }
}

//193050
