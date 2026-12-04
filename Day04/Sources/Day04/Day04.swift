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
    nil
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
    }.map { String($0) }


    while queue.isEmpty == false {
        let pattern = queue.removeFirst()
        if matches(pattern: pattern, barcode: barcode) {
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

func matches(pattern: String, barcode: String) -> Bool {
    let repeats = barcode.count / pattern.count

    var checkString = pattern
    for _ in 0 ..< repeats {
        checkString.append(pattern)
    }

    let barcodeArray = barcode.map { $0 }
    let checkStringArray = checkString.map { $0 }
    for i in 0 ..< barcode.count {
        if checkStringArray[i] != barcodeArray[i] &&
            barcodeArray[i] != "?" {
            return false
        }
    }

    return true
}
