import Testing
import Shared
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
        let neighbours = connectionsToNeighbours(connections)
        #expect(distanceBetween(start: 1297, destination: 941, neighbours: neighbours) == 29)
    }
}


@Suite struct Day06SecondStarTests {
    @Test func `the coordinate of lamp 7 should be `() {
        #expect(coordinateOfLamp(7,
                                 light1: Vector(x: 11, y: 20),
                                 light2: Vector(x: 10, y: 22),
                                 light3: Vector(x: 12, y: 20),
                                 in: exampleInput) == Vector(x: 12, y: 22))
    }

    @Test func `the coordinate of lamp 2026 should be `() {
        #expect(coordinateOfLamp(2026,
                                 light1: Vector(x: 47, y: 30),
                                 light2: Vector(x: 29, y: 59),
                                 light3: Vector(x: 56, y: 35),
                                 in: input) == Vector(x: 42, y: 40))
    }
}
