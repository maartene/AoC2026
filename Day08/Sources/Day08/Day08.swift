import Foundation
import Shared

@main
struct App {
    static func main() {
        print("Part 1: ", part1(input))
        print("Part 2: ", part2(input))
    }
}

func part1(_ input: Input) -> String {
    password(from: input)
}

func part2(_ input: Input) -> String {
    passwordWithLargeOffset(from: input)
}

func password(from input: Input) -> String {
    let longstring = lengthenString(input.seed, minLngth: input.passwordStart + input.passwordLength)

    let trimmedString = longstring.dropFirst(input.passwordStart - 1)
    let password = trimmedString.prefix(input.passwordLength)

    return String(password)
}

func lengthenString(_ seed: String, minLngth: Int) -> String {
    var resultArray = seed.map { $0 }

    var step = 0
    while resultArray.count < minLngth {
        var appendArray = [Character]()
        for i in 0 ... step {
            appendArray.append(resultArray[step + i])
        }

        resultArray.append(contentsOf: appendArray.reversed())
        step += 1
    }

    return resultArray.map { String($0) }
        .joined()

}

func passwordWithLargeOffset(from input: Input) -> String {
    let positionOffset = input.passwordStart + 100000000000000 - 1
    return (0 ..< input.passwordLength)
        .map {
            print("Decoding password letter: \($0)")
            return positionOffset + $0
        }
        .map { letterAtPosition($0, seed: input.seed) }
        .map { String($0) }
        .joined()
}

struct Input {
    let seed: String
    let passwordLength: Int
    let passwordStart: Int
}

func letterAtPosition(_ position: Int, seed: String) -> Character {
    if position < seed.count {
        let seedArray = seed.map { $0 }
        return seedArray[position]
    }

    let step = findStepFor(position: position, seed: seed)

    let positionInBottomRow = position - seed.count - triangleNumber(step)
    let positionReversed = 2 * step - positionInBottomRow

    return letterAtPosition(positionReversed, seed: seed)
}


func triangleNumber(_ n: Int) -> Int {
    n * (n + 1) / 2
}

func findStepFor(position: Int, seed: String) -> Int {
    var left = 0
    var right = Int(sqrt(Double(Int.max)))

    while left <= right {
        let middle = left + (right - left) / 2
        if (seed.count + triangleNumber(middle ) <= position) &&
            (seed.count + triangleNumber(middle + 1) > position) {
            return middle
        }

        if seed.count + triangleNumber(middle) > position {
            right = middle
        } else if seed.count + triangleNumber(middle) < position {
            left = middle
        } else {
            left += 1
        }
    }

    fatalError("Unable to find value")
}
