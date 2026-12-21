//
//  UnionFindTests.swift
//  Day09
//
//  Created by Maarten Engels on 21/12/2026.
//

import Testing
@testable import Day09

@Suite struct UnionFindTests {
    @Test func `in a fresh structure every entry is its own root`() {
        let uf = UnionFind(count: 10)

        for i in 0 ..< 10 {
            #expect(uf.find(i) == i)
            #expect(uf.setSize(of: i) == 1)
        }
    }

    @Test func `after a single union, 0 and 1 have the same root and size 2`() {
        var uf = UnionFind(count: 10)

        let newRoot = uf.union(0, 1)

        #expect(newRoot == 0)
        #expect(uf.find(1) == uf.find(0))
        #expect(uf.setSize(of: 1) == 2)
    }

    @Test func `after a single union, 2 is unaffected`() {
        var uf = UnionFind(count: 10)

        _ = uf.union(0, 1)

        #expect(uf.find(2) == 2)
        #expect(uf.setSize(of: 2) == 1)
    }

    @Test func `Transitivity: given union(0,1) and union(2,3), after union(1, 2) all four share a root and the size is 4.`() {
        var uf = UnionFind(count: 10)
        _ = uf.union(0, 1)
        _ = uf.union(3, 2)

        let newRoot = uf.union(1, 2)

        #expect(newRoot == 0)
        for i in 0 ... 3 {
            #expect(uf.find(i) == 0)
            #expect(uf.setSize(of: i) == 4 )
        }
    }

    @Test func `Idempotency: calling union(0, 1) twice doesn't change the size.`() {
        var uf = UnionFind(count: 10)
        _ = uf.union(0, 1)

        let newRoot = uf.union(1, 0)

        #expect(newRoot == 0)
        #expect(uf.setSize(of: 1) == 2)
    }

    @Test func `Value semantics: copy a structure retains all values`() {
        var uf = UnionFind(count: 10)
        _ = uf.union(0, 1)

        var copy = uf
        _ = copy.union(4, 5)

        #expect(uf.find(5) != copy.find(5))
        #expect(uf.setSize(of: 5) != copy.setSize(of: 5))
    }

    @Test func `Stress test: union a long chain`() {
        var uf = UnionFind(count: 10000)

        for i in 1 ..< 10000 {
            _ = uf.union(i, i - 1)
        }

        #expect(uf.find(9999) == 1)
    }
}


