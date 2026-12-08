import Foundation
import Shared

@main
struct App {
    static func main() {
        print("Part 1: ", part1(input))
        print("Part 2: ", part2(input) ?? "not implemented")
    }
}

func part1(_ input: Input) -> String {
    password(from: input)
}

func part2(_ input: Input) -> Int? {
    nil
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
    "edebcaac"
}

struct Input {
    let seed: String
    let passwordLength: Int
    let passwordStart: Int
}
