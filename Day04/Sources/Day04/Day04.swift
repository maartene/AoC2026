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

    var result = 0

    for i in 0 ..<  barcodes.count {
        print("Processing barcode: \(i)/\(barcodes.count) (\(barcodes[i])) ")
        result += minimumNumberOfInstructionsRequiredForBarcode( barcodes[i])
    }

    return result
}

func minimumNumberOfInstructionsRequiredForBarcode(_ barcode: String) -> Int {
    let numberOfColors = numberOfDifferentColors(in: barcode)
    if numberOfColors == 0 || numberOfColors == 1 {
        return 1
    }

    return permutate(in: barcode)
}

func numberOfDifferentColors(in barcode: String) -> Int {
    colorsInBarcode(in: barcode).count
}

func colorsInBarcode(in barcode: String) -> Set<Character> {
    var set = Set(barcode.map { $0 } )
    set.remove("?")
    return set
}

func permutate(in barcode: String) -> Int {
    let colorsInBarcode = colorsInBarcode(in: barcode)
    let barcodeArray = barcode.map { $0 }

    var queue = colorsInBarcode.filter {
        barcodeArray.first == $0 || barcodeArray.first == "?"
    }.map { [$0] }

    while queue.isEmpty == false {
        let pattern = queue.removeFirst()
        if matches(pattern: pattern, barcode: barcodeArray) {
            return pattern.count
        }

        for color in colorsInBarcode {
            if barcodeArray[pattern.count] == color || barcodeArray[pattern.count] == "?" {
                queue.append(pattern + String(color))
            }
        }
    }

    return barcode.count
}

func createPatterns(of size: Int, using colors: Set<Character>) -> [String] {
    var palette = [Character]()
    for color in colors {
        for _ in 0 ..< size {
            palette.append(color)
        }
    }

    let patterns = palette.uniquePermutations(ofCount: size)
        .map { String($0) }

    return patterns
}

func matches(pattern: [Character], barcode: [Character]) -> Bool {
    for i in 0 ..< barcode.count {
        if pattern[i % pattern.count] != barcode[i] &&
            barcode[i] != "?" {
            return false
        }
    }

    return true
}

func minimumNumberOfInstructionsRequiredOneBigString(for input: String) -> Int {
    let barcode = input.split(separator: "\n")
        .joined()

    print(barcode)

    let barcodeArray = barcode.map { $0 }

    for patternSize in 1 ... barcode.count {
        // is a barcode of a certain size possible???

        // a barcode of size barcodeSize, either
        // repeats the barcode to a certain size
        // or it never has two seperate values on a ? slot

        print("Testing pattern size: \(patternSize)")

        let pattern = Array(barcodeArray.prefix(patternSize))
        if newMatch(pattern: pattern, barcodeArray: barcodeArray) == false {
            continue
        } else {
            return patternSize
        }
    }

    return barcode.count
}

func newMatch(pattern: [Character], barcodeArray: [Character]) -> Bool {
    for i in 0 ..< barcodeArray.count {
        if pattern[i % pattern.count] == "?" {
            var position = i
            var firstLetter: Character = "?"
            while position < barcodeArray.count {
                if barcodeArray[position] != "?" {
                    if firstLetter == "?" {
                        firstLetter = barcodeArray[position]
                    } else if firstLetter != barcodeArray[position] {
                        return false
                    }
                }
                position += pattern.count
            }
        } else if pattern[i % pattern.count] == barcodeArray[i] || barcodeArray[i] == "?" {
            // still good
        } else {
            return false
        }
    }

    return true
}
