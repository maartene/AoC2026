import Shared

@main
struct App {
    static func main() {
        print("Part 1: ", part1(input) ?? "not implemented") // 1252
        print("Part 2: its one of these: ", part2(input))
    }
}

func part1(_ input: String) -> Int? {
    lampWithShortestTotalDistanceToAllOthers(input)
}

func part2(_ input: String) -> [Vector] {
    coordinateOfLamp(2026,
                     light1: Vector(x: 47, y: 30),
                     light2: Vector(x: 29, y: 59),
                     light3: Vector(x: 56, y: 35),
                     in: input)
}

func lampWithShortestTotalDistanceToAllOthers(_ input: String) -> Int {
    let connections = inputToConnections(input)
    print("Found \(connections.count) connections")
    let lamps = Set(connections.flatMap { $0 } )
    print("Found \(lamps.count) lamps")

    let neighbours = connectionsToNeighbours(connections)

    var lightCount = 0
    let distances = lamps.map { light in
        lightCount += 1
        print("Processing light \(lightCount) of \(lamps.count)")
        let distanceMap = distanceMapForLight(light, using: neighbours)
        return (light, distanceMap.reduce(0, +))
    }

    return distances.min {
        $0.1 < $1.1
    }!.0
}

func distanceMapForLight(_ light: Int, using neighbours: [Int: Set<Int>]) -> [Int] {
    var map = [Int: Int]()

    var queue = [(light, 0)]
    var visited = Set<Int>()
    while queue.isEmpty == false {
        let (currentLight, distance) = queue.removeFirst()

        for neighbour in neighbours[currentLight, default: []] where visited.contains(neighbour) == false {
            visited.insert(neighbour)
            map[neighbour] = distance + 1
            queue.append((neighbour, distance + 1))
        }
    }

    return map.values.map { $0 }
}

func connectionsToNeighbours(_ connections: Set<Set<Int>>) -> [Int: Set<Int>] {
    var result = [Int: Set<Int>]()
    for connection in connections {
        let permutations = permutationsWithReplacement(of: 2, values: Array(connection))
        for permutation in permutations where permutation.count == 2 {
            if var existingEntry = result[permutation[0]] {
                existingEntry.insert(permutation[1])
                result[permutation[0]] = existingEntry
            } else {
                result[permutation[0]] = Set([permutation[1]])
            }

            if var existingEntry = result[permutation[1]] {
                existingEntry.insert(permutation[0])
                result[permutation[1]] = existingEntry
            } else {
                result[permutation[1]] = Set([permutation[0]])
            }
        }
    }

    return result
}

func coordinateOfLamp(_ lamp: Int, light1: Vector, light2: Vector, light3: Vector, in input: String) -> [Vector] {
    let connections = inputToConnections(input)
    var distances = [Set<Int>: Int]()

    let distanceToLight1 = distanceBetween(start: lamp, destination: 1, connections: connections)
    let distanceToLight2 = distanceBetween(start: lamp, destination: 2, connections: connections)
    let distanceToLight3 = distanceBetween(start: lamp, destination: 3, connections: connections)

    let coordinateValues = (0 ... 200).map { $0 }
    let coordinates = permutationsWithReplacement(of: 2, values: coordinateValues)
        .compactMap { permutation in
            if permutation.count == 2 {
                return Vector(x: permutation[0], y: permutation[1])
            }
            return nil
        }

    var matches = Set<Vector>()
    for coordinate in coordinates {
        if coordinate.manhattanDistance(light1) == distanceToLight1 &&
            coordinate.manhattanDistance(light2) == distanceToLight2 &&
            coordinate.manhattanDistance(light3) == distanceToLight3
        {
            matches.insert(coordinate)
        }
    }

    return Array(matches)
}

// Tried: [(37,35), (43,41), (44,42), (45,43), (46,44), (39,37), (40,38), (41,39), (47,45),
// Still to try: (42,40), (38,36)]

func inputToConnections(_ input: String) -> Set<Set<Int>> {
    let lines = input.split(separator: "\n")
        .map { String($0) }

    var result = Set<Set<Int>>()
    for line in lines {
        let lineParts = line.split(separator: "-")
        let key = Int(lineParts[0])!
        let values = lineParts[1].split(separator: ",")
            .map { Int($0)! }

        for value in values {
            result.insert(Set([key, value]))
        }
    }

    return result
}

func distanceBetween(start: Int, destination: Int, connections: Set<Set<Int>>) -> Int? {
    func neighbours(of lamp: Int, in connections: Set<Set<Int>>) -> [Int] {
        let neighbourConnections = connections.filter { $0.contains(lamp) }
        return neighbourConnections.flatMap { $0 }
            .filter { $0 != lamp }
    }
    var queue = [(start, 0)]
    var visited = Set<Int>()

    while queue.isEmpty == false {
        let (currentLamp, distance) = queue.removeFirst()

        if currentLamp == destination {
            return distance
        }

        for neighbour in neighbours(of: currentLamp, in: connections) {
            if visited.contains(neighbour) == false {
                visited.insert(neighbour)
                let entry = (neighbour, distance + 1)
                queue.append(entry)
            }
        }
    }

    return nil
}
