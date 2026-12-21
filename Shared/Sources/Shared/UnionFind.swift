//
//  UnionFind.swift
//  Day09
//
//  Created by Maarten Engels on 21/12/2026.
//

public struct UnionFind {
    private var parent: [Int]
    private var size: [Int]

    public init(count: Int)  {     // every element is its own root, size 1
        size = [Int](repeating: 1, count: count)
        parent = Array(0 ..< count)
    }

    public func find(_ i: Int) -> Int {
        var _parent = parent[i]
        while _parent != parent[_parent] {
            _parent = parent[_parent]
        }

        return _parent
    }

    public mutating func union(_ a: Int, _ b: Int) -> Int {
        let rootA = find(a)
        let rootB = find(b)

        guard rootA != rootB else {
            // already in the same set
            return rootA
        }

        let (big, small) = size[rootA] >= size[rootB] ? (rootA, rootB) : (rootB, rootA)
        parent[small] = big
        size[big] += size[small]
        return big
    }

    public func setSize(of i: Int) -> Int {
        size[find(i)]
    }
}
