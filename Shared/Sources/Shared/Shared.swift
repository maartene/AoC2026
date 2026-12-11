public func convertStringToIntMatrix(_ input: String, separator: Character = " ") -> [[Int]] {
    let lines = input.split(separator: "\n").map(String.init)

    let matrix = lines.map { line in
        line.split(separator: separator)
            .map(String.init)
            .compactMap(Int.init)
    }

    return matrix
}

public func convertInputToMatrixOfCharacters(_ input: String) -> [[Character]] {
    let lines = input.split(separator: "\n").map(String.init)

    let characters: [[Character]] = lines.map { line in
        line.map { $0 }
    }

    return characters
}

public func stringToIntArray(_ string: any StringProtocol) -> [Int] {
    let stringArray = string.map { $0 }
        .map {
            String($0)
        }
    return stringArray.compactMap { Int($0) }
}


public func memoize<In: Hashable, Out>(_ f: @escaping (In) -> Out) -> (In) -> Out {
    var memo: [In: Out] = [:]
    return {
        if let result = memo[$0] {
            return result
        } else {
            let result = f($0)
            memo[$0] = result
            return result
        }
    }
}

extension Vector {
    public init(from string: String) {
        let numbers = string.matches(of: /-*\d+/)
            .map { String($0.0) }
            .map { Int($0)! }

        x = numbers[0]
        y = numbers[1]
    }
}

public func BFS(start: Vector, destination: Vector, unsafeSpots: Set<Vector>, mapSize: Vector)
    -> Int?
{
    // Queue for BFS and a set to keep track of visited points
    var queue: [(Vector, Int)] = [(start, 0)]  // (current point, distance)
    var visited: Set<Vector> = [start]

    while queue.isEmpty == false {
        let (current, distance) = queue.removeFirst()

        // Check if current point is the destination
        if current == destination {
            return distance
        }

        // Try to move in all directions
        for neighbour in current.neighbours {
            // Check if its within grid and not an occupied location
            if neighbour.x >= 0, neighbour.y >= 0, neighbour.x < mapSize.y, neighbour.y < mapSize.x,
                unsafeSpots.contains(neighbour) == false, visited.contains(neighbour) == false
            {
                queue.append((neighbour, distance + 1))
                visited.insert(neighbour)
            }
        }
    }

    return nil
}

public func BFS(start: Vector, destination: Vector, map: [[Character]]) -> Int? {
    let mapSize = Vector(x: map[0].count, y: map.count)

    // Queue for BFS and a set to keep track of visited points
    var queue: [(Vector, Int)] = [(start, 0)]  // (current point, distance)
    var visited: Set<Vector> = [start]

    while queue.isEmpty == false {
        let (current, distance) = queue.removeFirst()

        // Check if current point is the destination
        if current == destination {
            return distance
        }

        // Try to move in all directions
        for neighbour in current.neighbours {
            // Check if its within grid and not an occupied location
            if neighbour.x >= 0, neighbour.y >= 0, neighbour.x < mapSize.y, neighbour.y < mapSize.x,
                map[neighbour.y][neighbour.x] != "#", visited.contains(neighbour) == false
            {
                queue.append((neighbour, distance + 1))
                visited.insert(neighbour)
            }
        }
    }

    return nil
}

public func pow(_ base: Int, _ exponent: Int) -> Int {
    guard exponent >= 0 else {
        return 0
    }
    
    var result = 1
    for _ in 0 ..< exponent {
        result *= base
    }
    return result
}

/// creates permutations of the `values` passed in, up to length `count`
/// with replacement (while putting back values). I.e. every round allows all values to be added
/// contract with Swift Algorithms `permutations` which does not put values
/// back. I.e. it only selects every value once.
///
/// NOTE: the same sequence may be added to the result more than once
public func permutationsWithReplacement<T>(of count: Int, values: [T]) -> [[T]] {
    return addPermutationsWithReplacement(values: values, to: [[]], count: count)

    func addPermutationsWithReplacement(values: [T], to sequences: [[T]], count: Int) -> [[T]] {
        if count == 0 {
            return sequences
        }

        var result = sequences
        for sequence in sequences {
            for value in values {
                result.append(sequence + [value])
            }
        }

        return addPermutationsWithReplacement(values: values, to: result, count: count - 1)
    }
}

public func gcd(_ a: Int, _ b: Int) -> Int {
    if a == 0 {
        return b
    }

    return gcd(b % a, a)
}

public func gcd(_ ints: [Int]) -> Int {
    if ints.count == 1 {
        return ints[0]
    }

    var res = ints[0]

    for i in 1 ..< ints.count {
        res = gcd(ints[i], res)

        if res == 1 {
            return 1
        }
    }

    return res
}

public func lcm(_ a: Int, _ b: Int) -> Int {
    var res = max(a, b)

    // Keep incrementing by the larger number until divisible by both
    while res % a != 0 || res % b != 0 {
        res += max(a, b)
    }

    return res
}

public func lcm(_ ints: [Int]) -> Int {
    // Initialize res with first element
    var res = ints[0]

    // Iteratively compute LCM of res with each element
    for i in 1 ..< ints.count {
        res = lcm(res, ints[i])
    }

    return res
}

/// Sorts the ranges and merges any that overlap or touch, so no value is counted twice.
public func mergeRanges(_ ranges: [ClosedRange<Int>]) -> [ClosedRange<Int>] {
    let sortedRanges = ranges.sorted { $0.lowerBound < $1.lowerBound }
    var result = [ClosedRange<Int>]()

    for range in sortedRanges {
        if let last = result.last, range.lowerBound <= last.upperBound + 1 {
            result[result.count - 1] = last.lowerBound ... max(last.upperBound, range.upperBound)
        } else {
            result.append(range)
        }
    }

    return result
}
