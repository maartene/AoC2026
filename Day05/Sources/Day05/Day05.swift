import Foundation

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

    let permutations = combinations(of: 3, buttons: buttons)

    var result = Set<Int>()

    for permutation in permutations {
        result.insert(pressButtons(permutation))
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

func combinations(of count: Int, buttons: [Button]) -> [[Button]] {
    addCombinations(buttons: buttons, to: [[]], count: count)
}

func addCombinations(buttons: [Button], to sequences: [[Button]], count: Int) -> [[Button]] {
    if count == 0 {
        return sequences
    }

    var result = sequences
    for sequence in sequences {
        for button in buttons {
            result.append(sequence + [button])
        }
    }

    return addCombinations(buttons: buttons, to: result, count: count - 1)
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

func pressButtons(_ buttons: [Button]) -> Int {
    var result = 0
    for button in buttons {
        result = pressButton(button, value: result)
    }
    return result
}
