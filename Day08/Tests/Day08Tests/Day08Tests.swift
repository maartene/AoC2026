import Testing
@testable import Day08

@Suite struct Day08Tests {
    let exampleInput = Input(seed: "abcde", passwordLength: 8, passwordStart: 60)

    @Test func `password for the example input should be 'dceacbed'`() {
        #expect(password(from: exampleInput) == "dceacbed")
    }

    @Test func `password for the example input with a long offset should be 'edebcaac'`() {
        #expect(passwordWithLargeOffset(from: exampleInput) == "edebcaac")
    }

    @Test func `the letter at position 3 should be an 'd'`() {
        let result = letterAtPosition(3, seed: exampleInput.seed)
        #expect(result == "d")
    }

    @Test func `the letter at position 5 should be an 'a'`() {
        let result = letterAtPosition(5, seed: exampleInput.seed)
        #expect(result == "a")
    }

    @Test func `the letter at position 7 should be an 'b'`() {
        let result = letterAtPosition(7, seed: exampleInput.seed)
        #expect(result == "b")
    }

    @Test func `the letter at position 8 should be an 'e'`() {
        let result = letterAtPosition(8, seed: exampleInput.seed)
        #expect(result == "e")
    }

    @Test func `the letter at position 100000000000059 should be an 'e'`() {
        let result = letterAtPosition(100000000000059, seed: exampleInput.seed)
        #expect(result == "e")
    }

    @Test func `the letter at position 1000000 should be an 'e'`() {
        let result = letterAtPosition(1000000, seed: exampleInput.seed)
        #expect(result == "e")
    }
}
