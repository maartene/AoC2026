import Foundation
import Shared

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

    let permutations = permutationsWithReplacement(of: 3, values: buttons)

    let result = permutations.reduce(into: Set<Int>()) { result, permutation in
        result.insert(pressButtons(permutation))
    }

    return result.reduce(0, +)
}

/// BFS for entries that lead to different possible values
/// where the next value only depends on the current value + a button (an entry)
/// we keep track of all the entries we tried
/// eventually no new ones are available because either its an entry we already tried
/// or it doesnt do anything because button presses that would require more than
/// 4 digits don't do anything.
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
    var displayValuesFound = Set<Int>()//Set([0])

    var attempts = 0    // quick instrument to guage progress
    while queue.isEmpty == false {
        attempts += 1
        if attempts % 10_000 == 0{
            print("Attempt: \(attempts). Queue length: \(queue.count), Display values found: \(displayValuesFound.count)")
        }
        let entry = queue.removeFirst()
        triedEntries.insert(entry)

        let valueAfterExecutingEntry = pressButton(entry.nextButton, startValue: entry.displayValue)

        displayValuesFound.insert(valueAfterExecutingEntry)

        // early exit if somehow the input is able to create every value
        if displayValuesFound.count == 9999 {
            return displayValuesFound.reduce(0, +)
        }

        if valueAfterExecutingEntry != entry.displayValue {
            for button in buttons {
                let entry = Entry(displayValue: valueAfterExecutingEntry, nextButton: button)

                if triedEntries.contains(entry) == false {
                    queue.append(entry)
                }
            }
        }
    }

    return displayValuesFound.reduce(0, +)
}

func inputToButtons(_ input: String) -> [Button] {
    let inputs = input.split(separator: " ")
        .map { String($0) }
    return inputs.compactMap {
        Button.make($0)
    }
}

func pressButton(_ button: Button, startValue: Int) -> Int {
    var updatedValue = startValue
    switch button {
    case .number(let number):
        updatedValue *= 10
        updatedValue += number
    case .oct:
        let string = String(updatedValue, radix: 8)
        updatedValue = Int(string)!
    case .bksp:
        updatedValue /= 10
    case .multiply(let number):
        updatedValue *= number
    case .divide(let number):
        updatedValue /= number
    case .replace(let number1, let number2):
        var replaceString = String(updatedValue)
        replaceString.replace("\(number1)", with: "\(number2)")
        updatedValue = Int(replaceString)!
    }

    if updatedValue > 9999 {
        return startValue
    } else {
        return updatedValue
    }
}

func pressButtons(_ buttons: [Button]) -> Int {
    var result = 0
    for button in buttons {
        result = pressButton(button, startValue: result)
    }
    return result
}
