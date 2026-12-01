// The Swift Programming Language
// https://docs.swift.org/swift-book
public func hello() {
    print("Hello, world!")
}

func part1(_ input: String) -> Int {
    let numbers = input.split(separator: "\n")
        .compactMap { Int($0) }

    let occurances = findOccurances(numbers)

    let top3 = findHighestOccurances(3, in: occurances)

    return multiplyArray(top3)
}

func part2(_ input: String) -> Int {
    let numbers = input.split(separator: "\n")
        .compactMap { Int($0) }

    let occurances = findOccurances(numbers)

    let bottom3 = findHLowestOccurances(3, in: occurances)

    return multiplyArray(bottom3)
}

private func findOccurances(_ numbers: [Int]) -> [Int: Int] {
    numbers.reduce(into: [Int: Int]()) { result, number in
        result[number, default: 0] += 1
    }
}

private func multiplyArray(_ numbers: [Int]) -> Int {
    numbers.reduce(1) { result, number in
        result * number
    }
}

private func findHighestOccurances(_ top: Int, in occurances: [Int: Int]) -> [Int] {
    var occurances = occurances

    var result = [Int]()

    for _ in 0 ..< top {
        if let highestNumber = occurances.max(by: { $0.value < $1.value } )?.key {
            result.append(highestNumber)
            occurances.removeValue(forKey: highestNumber)
        }
    }

    return result
}

private func findHLowestOccurances(_ top: Int, in occurances: [Int: Int]) -> [Int] {
    var occurances = occurances

    var result = [Int]()

    for _ in 0 ..< top {
        if let highestNumber = occurances.min(by: { $0.value < $1.value } )?.key {
            result.append(highestNumber)
            occurances.removeValue(forKey: highestNumber)
        }
    }

    return result
}
