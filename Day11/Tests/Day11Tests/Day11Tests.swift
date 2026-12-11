import Testing
import Shared

@testable import Day11

let exampleInput =
    """
    acc = acc + 48 if acc < 460
    acc = 1538 - acc
    acc = 2109 - acc if acc > 1055
    acc = acc + 513
    acc = acc + -8 if acc > 1554
    acc = 3937 - acc
    acc = 4773 - acc if acc > 2385
    acc = acc + 1 if acc > 2380
    acc = 4765 - acc if acc < 2382
    acc = acc + -1 if acc < 2384
    acc = 4769 - acc if acc < 2385
    acc = acc + -359
    """

@Suite struct Day11FirstStarTests {
    // yes, this is backwards - see part 2
    @Test func `the item ID of location ID 2026 in the example program should be 3545`() {
        let program = parseInput(exampleInput)

        #expect(executeProgram(2026, in: program) == 3545)
    }

    @Test func `the item ID of location ID 2026 in the example input should be 3545`() {
        #expect(part1(exampleInput) == 3545)
    }

    @Test func `a simple example statement`() {
        let program = parseInput(
            """
            acc = acc + 10 if acc < 100
            acc = acc + 10 if acc < 100
            """
        )

        #expect(
            program[0]
                == Instruction(
                    lhs: .accumulator, rhs: .number(10), operation: .add, condition: .lessThan(100))
        )

        #expect(executeProgram(90, in: program) == 100)
    }
}

@Suite struct Day11SecondStarTests {
    @Test func `the number location IDs that produce item 2026 should be 40`() {
        let program = parseInput(exampleInput)
        let reversedProgram: [Instruction] = program.reversed()

        #expect(countLocationIDsOfItem(2026, reversedProgram: reversedProgram) == 40)
    }

    @Test func `location ID 423 should produce item number 2026`() {
        let program = parseInput(exampleInput)

        #expect(executeProgram(423, in: program) == 2026)
    }

    @Test(arguments: [
        ("acc = 1538 - acc", 1067, 471),
        ("acc = acc + 513", 1555, 1042),
        ("acc = 3937 - acc", 2390, 1547),
        ("acc = acc + -359", 2026, 2385),
    ]) func `invert instructions without conditions`(
        instructionString: String, input: Int, expectedResult: Int
    ) throws {
        let instruction = try #require(Instruction.make(from: instructionString))

        let invertedInstruction = instruction.inverseWithoutCondition
        print("Inverted instruction: ", invertedInstruction)

        #expect(invertedInstruction.execute(input) == expectedResult)
        #expect(instruction.execute(expectedResult) == input)
    }

    @Test func `random instructions`() {
        for i in 0..<100 {
            switch i % 4 {
            case 0:
                let instruction = Instruction(
                    lhs: .number(Int.random(in: -100...100)), rhs: .accumulator, operation: .add,
                    condition: nil)
                let invertedInstruction = instruction.inverseWithoutCondition
                let instructionResult = instruction.execute(1234)
                #expect(invertedInstruction.execute(instructionResult) == 1234)
            case 1:
                let instruction = Instruction(
                    lhs: .accumulator, rhs: .number(Int.random(in: -100...100)), operation: .add,
                    condition: nil)
                let invertedInstruction = instruction.inverseWithoutCondition
                let instructionResult = instruction.execute(1234)
                #expect(invertedInstruction.execute(instructionResult) == 1234)
            case 2:
                let instruction = Instruction(
                    lhs: .number(Int.random(in: -100...100)), rhs: .accumulator,
                    operation: .substract, condition: nil)
                let invertedInstruction = instruction.inverseWithoutCondition
                let instructionResult = instruction.execute(1234)
                #expect(invertedInstruction.execute(instructionResult) == 1234)
            case 3:
                let instruction = Instruction(
                    lhs: .accumulator, rhs: .number(Int.random(in: -100...100)),
                    operation: .substract, condition: nil)
                let invertedInstruction = instruction.inverseWithoutCondition
                let instructionResult = instruction.execute(1234)
                #expect(invertedInstruction.execute(instructionResult) == 1234)
            default: break
            }
        }
    }

    @Test func `invert with conditions`() throws {
        let instruction = try #require(Instruction.make(from: "acc = acc + 10 if acc < 100"))

        let acceptableValues = instruction.acceptableAccumulatorValuesFor(100)

        #expect(acceptableValues.contains(100))
        #expect(acceptableValues.contains(90))
    }

    @Test func `invert a range with conditions`() throws {
        let instruction = try #require(Instruction.make(from: "acc = acc + 10 if acc < 100"))

        let acceptableRanges = mergeRanges(instruction.acceptableAccumulatorRangesFor(95...105))

        #expect(acceptableRanges == [85...95, 100...105])
    }
}
