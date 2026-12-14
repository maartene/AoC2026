import Testing
@testable import Day12

let exampleInput =
"""
Room "T":

92tt9
2929t
TTt2T
ttt29
99t9t

##.##
##..#
..#..
#...#
##.##


Room "t":

t9tt9
9t2tt
t9t9t
tt22t
9tt29

##.##
##..#
..#..
#..##
##.##


Room "9":

92229
ttt9t
t2ttt
t9t29
9tt9t

##.##
###.#
..#..
#.###
##.##


Room "2":

92299
222t2
222t2
9t222
29229

##.##
#..##
..#..
##..#
##.##
"""

@Suite struct Day12FirstStarTests {
    @Test func `the minumum number of steps from west to east with zero recursive expansion for the example input should be`() {
        let rooms = inputToRooms(exampleInput)
        #expect(minimumNumberOfSteps(rooms: rooms, recursion: 0) == 6)
    }

    @Test func `the minimum number of steps from west to east with one recurive expansion for the example input should be 40`() {
        let rooms = inputToRooms(exampleInput)
        #expect(minimumNumberOfSteps(rooms: rooms, recursion: 1) == 40) 
    }

    @Test func `the minimum number of steps from west to east with eight recurive expansion for the example input should be 19472200`() {
        let rooms = inputToRooms(exampleInput)
        #expect(minimumNumberOfSteps(rooms: rooms, recursion: 9) == 19472200)
    }

    @Test func `the minimum number of steps from west to east with eight recurive expansion for the actual input should be 19472200`() {
        #expect(part1(exampleInput) == 19472200)
    }
}
