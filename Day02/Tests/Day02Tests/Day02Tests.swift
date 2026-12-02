import Testing
@testable import Day02

@Suite struct Day02FirstStarTests {

    @Test(arguments: [
        ("obbvb", 16),
        ("roygbv", 11),
        ("vbgyor", 30),
        ("vvvvvv", 35)
    ]) func part1_exampleInput(input: String, expectedDistance: Int) {
        #expect(part1(input) == expectedDistance)
    }

    @Test func part1_actualInput() {
        #expect(part1(input) == 3865)
    }
}
