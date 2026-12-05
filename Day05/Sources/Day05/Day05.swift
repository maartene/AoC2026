import Foundation
import Algorithms

@main
struct App {
    static func main() {
        print("Part 1: ", part1(input) ?? "not implemented")
        print("Part 2: ", part2(input) ?? "not implemented")
    }
}

func part1(_ input: String) -> Int? {
    sumAllPossibleValuesForAtMostThreeButtonPresses(in: input)
}

func part2(_ input: String) -> Int? {
    sumOfNumbersThatMicrowaveCanCreate(for: input)
}

func sumAllPossibleValuesForAtMostThreeButtonPresses(in input: String) -> Int {
    let buttons = inputToButtons(input)


    let permutationsOf1 = buttons.map { [$0] }
    let permutationsOf2 = permutationsOf2(buttons)
    let permutationsOf3 = permutationsOf3(buttons)

    let permutations = permutationsOf1 + permutationsOf2 + permutationsOf3

    var result = Set<Int>()

    let microwave = Microwave()

    for permutation in permutations {
        microwave.press(permutation)
        result.insert(microwave.display)
        microwave.reset()
    }
    return result.reduce(0, +)
}

func sumOfNumbersThatMicrowaveCanCreate(for input: String) -> Int {
    struct Entry: Hashable {
        let displayValue: Int
        let nextButton: Button
    }

    let buttons = inputToButtons(input)

    var queue = buttons.map {
        Entry(displayValue: 0, nextButton: $0)
    }

    var triedEntries = Set<Entry>()
    var displayValuesFound = Set<Int>()

    var attempts = 0
    while queue.isEmpty == false {
        attempts += 1
        if attempts % 10000 == 0{
            print("Attempt: \(attempts). Queue length: \(queue.count), Display values found: \(displayValuesFound.count)")
        }
        let attempt = queue.removeFirst()
        triedEntries.insert(attempt)

        let attemptValue = pressButton(attempt.nextButton, value: attempt.displayValue)

        displayValuesFound.insert(attemptValue)

        if displayValuesFound.count == 9999 {
            return displayValuesFound.reduce(0, +)
        }

        if attemptValue != attempt.displayValue {
            for button in buttons {
                let entry = Entry(displayValue: attemptValue, nextButton: button)

                if triedEntries.contains(entry) == false {
                    queue.append(entry)
                }
            }
        }
    }

    return displayValuesFound.reduce(0, +)
}

class Microwave {
    private(set) var display = 0

    func press(_ button: Button) {
        display = pressButton(button, value: display)
    }

    func press(_ buttons: [Button]) {
        for button in buttons {
            press(button)
        }
    }

    func reset() {
        display = 0
    }
}

func permutationsOf2(_ buttons: [Button]) -> [[Button]] {
    var result = [[Button]]()
    for b1 in buttons {
        for b2 in buttons {
            result.append([b1, b2])
        }
    }
    return result
}

func permutationsOf3(_ buttons: [Button]) -> [[Button]] {
    var result = [[Button]]()
    for b1 in buttons {
        for b2 in buttons {
            for b3 in buttons {
                result.append([b1, b2, b3])
            }
        }
    }
    return result
}

enum Button: Equatable, Hashable {
    case number(Int)
    case multiply(Int)
    case divide(Int)
    case oct
    case replace(Int, Int)
    case bksp

    static func make(_ string: String) -> Button? {
        var string = string
        string.replace("[", with: "")
        string.replace("]", with: "")


        if string == "oct" {
            return .oct
        }

        if string == "bksp" {
            return .bksp
        }


        if string.contains("->") {
            if let firstCharacter = string.first, let lastCharacter = string.last,
            let firstNumber = Int(String(firstCharacter)), let lastNumber = Int(String(lastCharacter)) {
                return .replace(firstNumber, lastNumber)
            }
        }

        if string.contains("/") {
            if let lastCharacter = string.last,
               let number = Int(String(lastCharacter)) {
                return .divide(number)
            }
        }

        if string.contains("*") {
            if let lastCharacter = string.last,
               let number = Int(String(lastCharacter)) {
                return .multiply(number)
            }
        }

        if string.count == 1, let number = Int(string) {
            return .number(number)
        }

        return nil
    }
}

func inputToButtons(_ input: String) -> [Button] {
    let inputs = input.split(separator: " ")
        .map { String($0) }
    return inputs.compactMap {
        Button.make($0)
    }
}

func pressButton(_ button: Button, value: Int) -> Int {
    var display = value
    switch button {
    case .number(let number):
        display *= 10
        display += number
    case .oct:
        let string = String(display, radix: 8)
        display = Int(string)!
    case .bksp:
        display /= 10
    case .multiply(let number):
        display *= number
    case .divide(let number):
        display /= number
    case .replace(let number1, let number2):
        var replaceString = String(display)
        replaceString.replace("\(number1)", with: "\(number2)")
        display = Int(replaceString)!
    }

    if display > 9999 {
        return value
    } else {
        return display
    }
}
