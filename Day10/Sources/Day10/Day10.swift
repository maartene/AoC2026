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
        .sorted { $0.x < $1.x }
    
    let shelterPositionForRobots = region.filter { $0 == "S"}
    .sorted { $0.x < $1.x }

    precondition(robotPositions.count == shelterPositionForRobots.count)

    struct Entry {
        let robotPositions: [Vector]
        let instructionCount: Int
        let estimatedCost: Int

        init(robotPositions: [Vector], instructionCount: Int, shelterPositionForRobots: [Vector]) {
            self.robotPositions = robotPositions
            self.instructionCount = instructionCount
            self.estimatedCost = zip(robotPositions, shelterPositionForRobots)
                .map { robotPosition, shelterPosition in
                    robotPosition.manhattanDistance(shelterPosition)
                }.max()! + instructionCount
        }
    }

    var queue = PriorityQueue<Entry> {
        $0.estimatedCost < $1.estimatedCost
    }
    queue.push(Entry(robotPositions: robotPositions, instructionCount: 0, shelterPositionForRobots: shelterPositionForRobots))

    var visited = Set([robotPositions])

    var step = 0
    while queue.isEmpty == false {
        step += 1

        let entry = queue.pop()!
        visited.insert(entry.robotPositions)

        if step % 100_000 == 0 {
            print(step, queue.count, entry.instructionCount)
        }

        if entry.robotPositions.allSatisfy({ region[$0] == "S" }) {
            return entry.instructionCount
        }

        for direction in Direction.allCases {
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
                queue.push(Entry(robotPositions: newRobotPositions, instructionCount: entry.instructionCount + 1, shelterPositionForRobots: shelterPositionForRobots))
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
