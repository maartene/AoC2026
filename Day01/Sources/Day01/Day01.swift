func part1(_ input: String) -> Int {
    let occurances = inputToOccurances(input)

    let top3 = findFirstThreeFromSortedOccurances(3, in: occurances, reversed: true)

    return multiplyArray(top3)
}

func part2(_ input: String) -> Int {
    let occurances = inputToOccurances(input)

    let bottom3 = findFirstThreeFromSortedOccurances(3, in: occurances)

    return multiplyArray(bottom3)
}

private func inputToOccurances(_ input: String) -> [Int: Int] {
    let numbers = input.split(separator: "\n")
        .compactMap { Int($0) }

    return findOccurances(numbers)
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

private func findFirstThreeFromSortedOccurances(_ top: Int, in occurances: [Int: Int], reversed: Bool = false) -> [Int] {
    var sortedOccurences = occurances.sorted {
        $0.value < $1.value
    }.map {
        $0.key
    }

    if reversed {
        sortedOccurences = sortedOccurences.reversed()
    }

    return [
        sortedOccurences[0],
        sortedOccurences[1],
        sortedOccurences[2]
    ]
}
