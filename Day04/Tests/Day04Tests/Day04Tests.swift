import Testing
@testable import Day04

let exampleInput =
"""
rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???
"""

@Suite struct Day04FirstStarTests {
    @Test func `minimal total number of instructions required for the example input`() {
        #expect(minimumNumberOfInstructionsRequired(for: exampleInput) == 16)
    }

    @Test(arguments: [
        ("rgbrgbrgbr", 3),
        ("?rv", 2),
        ("o??v???y", 5),
        ("??bg?v??", 4),
        ("??b?????", 1),
        ("???", 1),
        ("vgr?bv??", 1)
    ]) func `minimal total number of instructions required for a single barcode`(barcode: String, expectedMinimumNumberOfInstructions: Int) {
        #expect(minimumNumberOfInstructionsRequiredForBarcode(barcode) == expectedMinimumNumberOfInstructions)
    }
}
