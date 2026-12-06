import Testing
@testable import Day06

let exampleInput =
"""
7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
"""

@Suite struct Day06FirstStarTests {
    @Test func `the middle lamp in the example input should be 6`() {
        #expect(lampWithShortestTotalDistanceToAllOthers(exampleInput) == 6)
    }

    @Test func `an actual distance`() {

        let connections = inputToConnections(input)

        var distances = [Set<Int>: Int]()
        distanceBetween(start: 1297, destination: 941, connections: connections, distances: &distances)
    }
}
