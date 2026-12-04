import Algorithms

@main
struct App {
    static func main() {
        print("Part 1: ", part1(input) ?? "not implemented")
        print("Part 2: ", part2(input) ?? "not implemented")
    }
}

func part1(_ input: String) -> Int? {
    minimumNumberOfInstructionsRequired(for: input)
}

func part2(_ input: String) -> Int? {
    minimumNumberOfInstructionsRequiredOneBigString(for: input)
}

func minimumNumberOfInstructionsRequired(for input: String) -> Int {
    let barcodes = input.split(separator: "\n")
        .map { String($0) }

    return barcodes.map {
        minimumNumberOfInstructionsRequiredForBarcode($0)
    }.reduce(0, +)
}

func minimumNumberOfInstructionsRequiredOneBigString(for input: String) -> Int {
    let barcode = input.split(separator: "\n")
        .joined()

    return minimumNumberOfInstructionsRequiredForBarcode(barcode)
}

func minimumNumberOfInstructionsRequiredForBarcode(_ barcode: String) -> Int {
    let barcodeArray = barcode.map { $0 }

    for patternSize in 1 ... barcode.count {
        // is a barcode of a certain size possible
        let pattern = Array(barcodeArray.prefix(patternSize))
        if matches(pattern: pattern, barcodeArray: barcodeArray) {
            return patternSize
        }
    }

    return barcode.count
}

func matches(pattern: [Character], barcodeArray: [Character]) -> Bool {
    for i in 0 ..< barcodeArray.count {
        if matchCharacter(at: i, barcodeArray: barcodeArray, pattern: pattern) == false {
            return false
        }
    }

    return true
}

func matchCharacter(at position: Int, barcodeArray: [Character], pattern: [Character]) -> Bool {
    let patternCharacter = pattern[position % pattern.count]
    let barcodeCharachter = barcodeArray[position]
    if patternCharacter == "?" {
        if checkQuestionMark(at: position, barcodeArray: barcodeArray, pattern: pattern) == false {
            return false
        }
    } else if patternCharacter == barcodeCharachter || barcodeCharachter == "?" {
        // still good
        
    } else {
        return false
    }

    return true
}

fileprivate func checkQuestionMark(at position: Int, barcodeArray: [Character], pattern: [Character]) -> Bool {
    var letterToCompateTo: Character?

    for questionMarkPosition in stride(from: position, to: barcodeArray.count, by: pattern.count) {
        let barcodeCharacter = barcodeArray[questionMarkPosition]
        if  barcodeCharacter != "?" {
            if letterToCompateTo == nil {
                letterToCompateTo = barcodeCharacter
            } else if letterToCompateTo != barcodeCharacter {
                return false
            }
        }
    }

    return true
}
