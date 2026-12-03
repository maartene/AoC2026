import Shared

@main
struct App {
    static func main() {
        print("Part 1: ", part1(input) ?? "not implemented")
        print("Part 2: ", part2(input) ?? "not implemented")
    }
}

func part1(_ input: String) -> Int? {
    countSquares(in: input, allowRotation: false)

}

func part2(_ input: String) -> Int? {
    countSquares(in: input, allowRotation: true)
}

// MARK: Part 2
func countSquares(in input: String, allowRotation: Bool) -> Int {
    let trees = convertInputToSetOfTrees(input)

    var result = Set<Set<Vector>>()
    for tree1 in trees {
        for tree2 in trees where tree1 != tree2 {
            let offset = tree2 - tree1
            if allowRotation || offset.y == 0 {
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
    }

    return result.count
}

func convertInputToSetOfTrees(_ input: String) -> Set<Vector> {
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
}
