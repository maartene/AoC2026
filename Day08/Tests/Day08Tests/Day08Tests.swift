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

//    @Test func `show end of large lengthened string`() {
//        let result = lengthenString(exampleInput.seed, minLngth: 3000)
//        print(result.dropFirst(result.count - 100))
//    }

}
