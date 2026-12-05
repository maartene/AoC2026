import Testing
@testable import Day05

let exampleInput = "[9] [*9] [/2] [1->9] [oct] [bksp]"

@Suite struct Day05FirstStarTests {
    @Test func `convert input string into buttons`() {
        let buttons = inputToButtons(exampleInput)

        #expect(buttons == [
            .number(9),
            .multiply(9),
            .divide(2),
            .replace(1, 9),
            .oct,
            .bksp
        ])
    }

    @Test func `input [9] sets value 9 to the display`() {
        #expect(pressButton(.number(9), startValue: 0) == 9)
    }

    @Test(arguments: [
        ([Button.number(9), .oct, .bksp], 1),
        ([Button.number(9), .multiply(9), .replace(1, 9)], 89),
        ([Button.number(9), .divide(2), .multiply(9)], 36)
    ]) func `input a series of buttons`(presses: [Button], expectedValue: Int) {
        #expect(pressButtons(presses) == expectedValue)
    }

    @Test func `the sum of all values that can be created with at most three button presses for the example input is 4268`() {
        #expect(sumAllPossibleValuesForAtMostThreeButtonPresses(in: exampleInput) == 4268)
    }
}

@Suite struct Day05SecondStarTests {
    @Test func `the sum of all numbers that the example input can create is 35332647`() {
        #expect(sumOfNumbersThatMicrowaveCanCreate(for: exampleInput) == 35332647)
    }

    @Test func `a microvate that can create every number`() {
        let crazyMachine = "[1] [2] [3] [4] [5] [6] [7] [8] [9] [0]"
        #expect(sumOfNumbersThatMicrowaveCanCreate(for: crazyMachine) == 49986000)
    }
}
