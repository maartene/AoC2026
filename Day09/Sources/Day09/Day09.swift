import Shared

@main
struct App {
    static func main() {
        print("Part 1: ", part1(input) ?? "not implemented")
        print("Part 2: ", part2(input) ?? "not implemented")
    }
}

func part1(_ input: String) -> Int? {
    nil
}

func part2(_ input: String) -> Int? {
    nil
}

func timeToPrint(_ board: Matrix<Character>) -> Int {
    let connectionPrintTimeMap: [Character: Int] = [
        "|": 2,
        "-": 3,
        "F": 5,
        "7": 7,
        "L": 11,
        "J": 13
    ]

    var result = 0

    for y in 0 ..< board.height {
        for x in 0 ..< board.width {
            let coordinate = Vector(x: x, y: y)
            let character = board[coordinate]
            if let connectionValue = connectionPrintTimeMap[character] {
                let positionFactor = 1 + y + x * 1000
                result += positionFactor * connectionValue
            }
        }
    }

    return result
}
