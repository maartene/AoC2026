import Shared

@main
struct App {
    static func main() {
        print("Part 1: ", part1(input) ?? "not implemented") // 1252
        print("=========================")
        print("Part 2: ", part2(input) ?? "nothing found")
    }
}

func part1(_ input: String) -> Int? {
    lampWithShortestTotalDistanceToAllOthers(input)
}

func part2(_ input: String) -> Vector? {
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

    // create a bi-directional map from every light to every neighbour light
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

func coordinateOfLamp(_ lamp: Int, light1: Vector, light2: Vector, light3: Vector, in input: String) -> Vector? {
    let connections = inputToConnections(input)
    let neighbours = connectionsToNeighbours(connections)

    let potentialPositions = potentialCoordinatesOfLamp(lamp, light1: light1, light2: light2, light3: light3, in: input)
    if potentialPositions.count == 1 {
        return potentialPositions.first
    }

    print("More than one coordinate candidate. Need to refine further.")

    let lights = Set(neighbours.keys)

    print("First, find a couple of lights that can only have one position")
    var singlePositionLights = [Int: Vector]()
    var lightCount = 0
    for light in lights {
        lightCount += 1
        print("Processing light \(lightCount) of \(lights.count)")
        let potentialCoordinates = potentialCoordinatesOfLamp(light, light1: light1, light2: light2, light3: light3, in: input)
        if potentialCoordinates.count == 1 {
            print("Found a light with only one position: \(light)")
            singlePositionLights[light] = potentialCoordinates.first!
        }

        if singlePositionLights.count > 10 {
            break
        }
    }

    print("Now use these fixed position lights together with the ones we know of to better triangulate")
    var fixedLights: [Int: Vector] = [
        1: light1,
        2: light2,
        3: light3
    ]
    fixedLights.merge(singlePositionLights, uniquingKeysWith: { v1, v2 in v2 })
    let refinedPotentialPositions = potentialCoordinatesOfLamp(lamp, lights: fixedLights, in: input)

    return refinedPotentialPositions.first
}

func potentialCoordinatesOfLamp(_ lamp: Int, light1: Vector, light2: Vector, light3: Vector, in input: String) -> Set<Vector> {
    potentialCoordinatesOfLamp(
        lamp,
        lights: [
            1: light1,
            2: light2,
            3: light3
        ],
        in: input)
}

func potentialCoordinatesOfLamp(_ lamp: Int, lights: [Int: Vector], in input: String) -> Set<Vector> {
    let connections = inputToConnections(input)
    let neighbours = connectionsToNeighbours(connections)

    var fixedLightsDistances = [(lightIndex: Int, lightPosition: Vector, distance: Int)]()
    for light in lights {
        fixedLightsDistances.append((lightIndex: light.key, lightPosition: light.value, distance: distanceBetween(start: lamp, destination: light.key, neighbours: neighbours)!))
    }

    let coordinateValues = (0 ... 200).map { $0 }
    let coordinates = permutationsWithReplacement(of: 2, values: coordinateValues)
        .compactMap { permutation in
            if permutation.count == 2 {
                return Vector(x: permutation[0], y: permutation[1])
            }
            return nil
        }

    var potentialMatches = Set<Vector>()
    for coordinate in coordinates {
        if fixedLightsDistances.allSatisfy( { light in
            coordinate.manhattanDistance(light.lightPosition) == light.distance
        }) {
            potentialMatches.insert(coordinate)
        }
    }
    return potentialMatches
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

func distanceBetween(start: Int, destination: Int, neighbours: [Int: Set<Int>]) -> Int? {
    var queue = [(start, 0)]
    var visited = Set<Int>()

    while queue.isEmpty == false {
        let (currentLamp, distance) = queue.removeFirst()

        if currentLamp == destination {
            return distance
        }

        for neighbour in neighbours[currentLamp, default: []] {
            if visited.contains(neighbour) == false {
                visited.insert(neighbour)
                let entry = (neighbour, distance + 1)
                queue.append(entry)
            }
        }
    }

    return nil
}
