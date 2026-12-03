import Shared

@main
struct App {
    static func main() {
        print("Part 1: ", part1(input) ?? "not implemented")
        print("Part 2: ", part2(input) ?? "not implemented")
    }
}

func part1(_ input: String) -> Int? {
    countSquares(in: input)
}

func part2(_ input: String) -> Int? {
    countSquaresRotated(in: input)
}

func countSquares(in input: String) -> Int {
    let cells = convertInputToMatrixOfCharacters(input)
    let map = Matrix(cells)
        .map { $0 == "#" }

    var result = 0
    for x in 0 ..< map.width {
        for y in 0 ..< map.height {
            result += testCellForSquares(Vector(x: x, y: y), in: map)
        }
    }

    return result
}

func testCellForSquares(_ coordinate: Vector, in map: Matrix<Bool>) -> Int {
    var result = 0
    for squareSize in 1 ..< map.width {
        if testCellForSquare(coordinate, squareSize: squareSize, in: map) {
            result += 1
        }
    }
    return result
}

func testCellForSquare(_ coordinate: Vector, squareSize: Int, in map: Matrix<Bool>) -> Bool {
    guard coordinate.x + squareSize < map.width && coordinate.y + squareSize < map.height else {
        return false
    }

    let topLeft = map[coordinate]
    let topRight = map[coordinate + Vector.right * squareSize]
    let bottomLeft = map[coordinate + Vector.up * squareSize]
    let bottomRight = map[coordinate + Vector.up * squareSize + Vector.right * squareSize]

    return topLeft && topRight && bottomLeft && bottomRight
}

// MARK: Part 2
func countSquaresRotated(in input: String) -> Int {
    let trees = {
        let cells = convertInputToMatrixOfCharacters(input)
        var result = Set<Vector>()
        for y in 0 ..< cells.count {
            for x in 0 ..< cells[0].count {
                if cells[y][x] == "#" {
                    result.insert(Vector(x: x, y: y))
                }
            }
        }
        return result
    }()

    var result = Set<Set<Vector>>()
    for tree1 in trees {
        for tree2 in trees where tree1 != tree2 {
            let offset = tree2 - tree1
            let tree3 = tree1 + offset + Vector(x: -offset.y, y: offset.x)
            let tree4 = tree1 + Vector(x: -offset.y, y: offset.x)
            if trees.contains(tree3) && trees.contains(tree4) {
                let matchSet = Set([
                    tree1, tree2, tree3, tree4
                ])
                result.insert(matchSet)
            }
        }
    }

    return result.count
}
