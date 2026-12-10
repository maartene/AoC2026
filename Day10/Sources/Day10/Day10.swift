import Shared

@main
struct App {
    static func main() {
        print("Part 1: ", part1(input))
        print("Part 2: ", part2(input) ?? "not implemented")
    }
}

func part1(_ input: String) -> Int {
    minimumInstructionsCount(for: input)
}

func part2(_ input: String) -> Int? {
    nil
}

func minimumInstructionsCount(for input: String) -> Int {
    let regions = inputToRegions(input)
    let answers = regions.map { minimumInstructionsCountForRegion($0) }
    return answers.reduce(1, *)
}

func minimumInstructionsCountForRegion(_ region: Matrix<Character>) -> Int {
    let robots = region.filter { $0 == "@" }

    var result = 0

    for robot in robots {
        result += bfs(startPosition: robot, in: region)
    }

    return result
}

func bfs(startPosition: Vector, in region: Matrix<Character>) -> Int {
    struct Entry {
        var currentPosition: Vector
        var instructionCount: Int
    }

    var queue = [Entry(currentPosition: startPosition, instructionCount: 0)]
    var visited = Set<Vector>()

    while queue.isEmpty == false {
        let entry = queue.removeFirst()

        if region.safeRetrieveValue(at: entry.currentPosition) == "S" {
            return entry.instructionCount
        }

        for neighbour in entry.currentPosition.neighbours where visited.contains(neighbour) == false {
            if neighbour.x >= 0 && neighbour.x < region.width &&
                neighbour.y >= 0 && neighbour.y < region.height && region[neighbour] != "#" {
                visited.insert(neighbour)
                queue.append(Entry(currentPosition: neighbour, instructionCount: entry.instructionCount + 1))
            }
        }
    }

    fatalError("Unable to create path")
}

func inputToRegions(_ input: String) -> [Matrix<Character>] {
    let lines = input.split(separator: "\n\n")
        .map { String($0) }

    let regions = lines.map {
        Matrix(convertInputToMatrixOfCharacters($0))
    }

    return regions
}
