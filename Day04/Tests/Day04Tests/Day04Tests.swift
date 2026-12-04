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
        ("???", 1)
    ]) func `minimal total number of instructions required for a single barcode`(barcode: String, expectedMinimumNumberOfInstructions: Int) {
        #expect(minimumNumberOfInstructionsRequiredForBarcode(barcode) == expectedMinimumNumberOfInstructions)
    }
}

@Suite struct Day04SecondStarTests {
    let exampleInput =
    """
    rro??
    ?g
    ?g???
    ??r?????
    ??g?
    ??
    yy?v?o
    ???v
    b?g??
    ?y??v?or
    ????r?o
    ??
    ?????
    ?r??v?r
    """
    @Test func `minimal total number of instructions required for the example input`() {
        #expect(minimumNumberOfInstructionsRequiredOneBigString(for: exampleInput) == 16)
    }

    @Test(arguments: [
        ("rgbrgbrgbr", 3),
        ("?rv", 2),
        ("o??v???y", 5),
        ("??bg?v??", 4),
        ("??b?????", 1),
        ("???", 1)
    ]) func `minimal total number of instructions required for a single barcode`(barcode: String, expectedMinimumNumberOfInstructions: Int) {
        #expect(minimumNumberOfInstructionsRequiredOneBigString(for: barcode) == expectedMinimumNumberOfInstructions)
    }
}
