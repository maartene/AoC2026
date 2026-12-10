import Testing
@testable import Shared

@Suite struct `Matrix should` {
    @Test func `when transposed return the transposed matrix`() {
        let matrix = Matrix([
            [1, 2, 3],
            [4, 5, 6],
        ])
        
        let expectedTransposedMatrix = Matrix([
            [1, 4],
            [2, 5],
            [3, 6]
        ])
        
        #expect(matrix.transposed() == expectedTransposedMatrix)
    }
}




@Test func `gcd of several numbers`() throws {
    #expect(gcd([2, 4, 6, 8]) == 2)
}

@Test func `lcm of several numbers`() throws {
    #expect(lcm([1, 2, 8, 3]) == 24)
}

@Test func `gcd of several other numbers`() throws {
    #expect(gcd([10, 15, 50, 25]) == 5)
}
