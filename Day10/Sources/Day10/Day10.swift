import Shared

@main
struct App {
    static func main() {
        print("Part 1: ", part1(input))
        print("Part 2: ", part2(input))
    }
}

func part1(_ input: String) -> Int {
    minimumInstructionsMultipliedForRegions(in: input)
}

func part2(_ input: String) -> Int {
    minimumBroadcastInstructionsCountMultipliedForRegions(in: input)
}

func minimumInstructionsMultipliedForRegions(in input: String) -> Int {
    let regions = inputToRegions(input)
    let answers = regions.map { minimumInstructionsCountForRegion($0) }
    return answers.reduce(1, *)
}

func minimumBroadcastInstructionsCountMultipliedForRegions(in input: String) -> Int {
    let regions = inputToRegions(input)
    var stepCount = 0
    let answers = regions.map {
        stepCount += 1
        print("Proecssing region \(stepCount) of \(regions.count)")
        return minimumBroadcastInstructionsCountForRegion($0)
    }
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

// MARK: Part 2
func minimumBroadcastInstructionsCountForRegion(_ region: Matrix<Character>) -> Int {
    func canEnter(_ position: Vector) -> Bool {
        guard position.x >= 0 && position.x < region.width &&
                position.y >= 0 && position.y < region.height else {
            return false
        }

        guard region[position] != "#" else {
            return false
        }

        return true
    }

    let robotPositions = region.filter { $0 == "@" }

    struct Entry {
        let robotPositions: [Vector]
        let instructions: String
    }

    var queue = [Entry(robotPositions: robotPositions, instructions: "")]
    var visited = Set([robotPositions])

    var step = 0
    while queue.isEmpty == false {
        step += 1
        let entry = queue.removeFirst()

        if step % 10_000 == 0 {
            print(step, queue.count, entry.instructions)
        }

        if entry.robotPositions.allSatisfy({ region[$0] == "S" }) {
            return entry.instructions.count
        }

        for direction in Direction.allCases {
            let instructions = entry.instructions + String(direction.rawValue)

            var newRobotPositions = [Vector]()
            for robotPosition in entry.robotPositions {
                if canEnter(robotPosition + direction.toVector) {
                    newRobotPositions.append(robotPosition + direction.toVector)
                } else {
                    // stay in place
                    newRobotPositions.append(robotPosition)
                }
            }

            if visited.contains(newRobotPositions) == false {
                visited.insert(newRobotPositions)
                queue.append(Entry(robotPositions: newRobotPositions, instructions: instructions))
            }
        }
    }

    fatalError("Unable to find solution")
}

enum Direction: Character, CaseIterable {
    case up = "U"
    case down = "D"
    case right = "R"
    case left = "L"

    var toVector: Vector {
        switch self {
        case .right: return Vector(x: 1, y: 0)
        case .up: return Vector(x: 0, y: -1)
        case .down: return Vector(x: 0, y: 1)
        case .left: return Vector(x: -1, y: 0)
        }
    }
}
