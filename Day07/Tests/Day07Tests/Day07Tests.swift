import Testing
import Shared
@testable import Day07

@Suite struct Day07FirstStarTests {
    let exampleInput =
    """
    A is at 10606,13707
    B is +17,-161 from A
    C is -91,+60 from D
    E is at 10379,13888
    G is +0,-0 from H
    SHOVEL is between F and C
    F is at 9960,13817
    D is between E and B
    """
    @Test func `shovel is at 10185,13797 in the example input as instructions`() {
        let exampleInstructions: [String: Instruction] = [
            "A": .absolute(Vector(x: 10606, y: 13707)),
            "B": .delta(Vector(x: 17, y: -161), "A"),
            "C": .delta(Vector(x: -91, y: 60), "D"),
            "E": .absolute(Vector(x: 10379, y: 13888)),
            "G": .delta(Vector(x: 0, y: 0), "H"),
            "SHOVEL": .between("F", "C"),
            "F": .absolute(Vector(x: 9960, y: 13817)),
            "D": .between("E", "B")
        ]

        #expect(positionOf("SHOVEL", in: exampleInstructions) == "10185,13797")
    }

    @Test func `shovel is at 10185,13797 in the example input`() {
        #expect(part1(exampleInput) == "10185,13797")
    }
}
