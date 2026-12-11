import Testing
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

        #expect(itemIDOfLocation(2026, in: program) == 3545)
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

        #expect(program[0] == Instruction(lhs: .accumulator, rhs: .number(10), operation: .add, condition: .lessThan(100)))

        #expect(itemIDOfLocation(90, in: program) == 100)
    }
}

@Suite struct Day11SecondStarTests {
    @Test func `the number location IDs that produce item 2026 should be 40`() {
        let program = parseInput(exampleInput)

        #expect(countLocationIDsOfItem(2026, in: program) == 40)
    }

    @Test func `location ID 423 should produce item number 2026`() {
        let program = parseInput(exampleInput)

        #expect(itemIDOfLocation(423, in: program) == 2026)
    }
}
