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

@Suite struct Day02SecondStarTests {
    @Test(arguments: [
        ("rybryb", "rrbbyy"),
        ("vrvbvg", "rvvvbg"),
    ]) func `rearrange program to maximize length`(input: String, optimizedProgram: String) {
        #expect(rearrange(input) == optimizedProgram.compactMap { Color.make($0) } )
    }

    @Test(arguments: [
        ("rybryb", 32),
        ("vrvbvg", 33),
        ("groovyyoyo", 55),
        ("roygbvroygbvroygbv", 103)
    ]) func part2_exampleInput(input: String, expectedDistance: Int) {
        #expect(part2(input) == expectedDistance)
    }

    @Test func part2_actualInput() {
        #expect(part2(input) == 6271)
    }
}
