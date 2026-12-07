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
        let exampleInstructions: Set<Instruction> = [
            Instruction(resultKey: "A", kind: .absolute(Vector(x: 10606, y: 13707))),
            Instruction(resultKey: "B", kind: .delta(Vector(x: 17, y: -161), "A")),
            Instruction(resultKey: "C", kind: .delta(Vector(x: -91, y: 60), "D")),
            Instruction(resultKey: "E", kind: .absolute(Vector(x: 10379, y: 13888))),
            Instruction(resultKey: "G", kind: .delta(Vector(x: 0, y: 0), "H")),
            Instruction(resultKey: "SHOVEL", kind: .between("F", "C")),
            Instruction(resultKey: "F", kind: .absolute(Vector(x: 9960, y: 13817))),
            Instruction(resultKey: "D", kind: .between("E", "B"))
        ]

        #expect(positionOf2("SHOVEL", in: exampleInstructions) == "10185,13797")
    }

    @Test func `shovel is at 10185,13797 in the example input`() {
        #expect(part1(exampleInput) == "10185,13797")
    }
}

@Suite struct Day07SecondStarTests {

    @Test func `C is at 12,8`() {
            let exampleInput =
            """
            A is at 10,12
            A is -2,4 from C
            """
            // C is at 12,8

            let instructions = Set(exampleInput.split(separator: "\n")
                .map { String($0) }
                .compactMap { Instruction.make($0) }
            )

            #expect(positionOf2("C", in: instructions) == "12,8")
        }


    @Test func `C is at 6,18`() {
        let exampleInput =
        """
        A is at 10,12
        A is between F and C
        F is at 14,6
        """
        // C is at 6,18

        let instructions = Set(exampleInput.split(separator: "\n")
            .map { String($0) }
            .compactMap { Instruction.make($0) }
                               )

        #expect(positionOf2("C", in: instructions) == "6,18")
    }

    @Test func `C is at -240,64`() {
        let exampleInput =
        """
        A is at 10,12
        B is between F and C
        F is at 14,6
        B is -123,23 from A
        """
        // C is at -240,64

        let instructions = Set(exampleInput.split(separator: "\n")
            .map { String($0) }
            .compactMap { Instruction.make($0) }
                               )

        #expect(positionOf2("C", in: instructions) == "-240,64")
    }
}
