import Shared

@main
struct App {
    static func main() {
        print("Part 1: ", part1(input) ?? "not implemented")
        print("Part 2: ", part2(input) ?? "not implemented")
    }
}

func part1(_ input: String) -> Int? {
    let rooms = inputToRooms(input)
    return minimumNumberOfSteps(rooms: rooms, recursion: 9)
}

func part2(_ input: String) -> Int? {
    nil
}

func minimumNumberOfSteps(rooms: [Room], recursion: Int) -> Int? {
    var cache = [CacheEntry: [Set<Direction>: Int]]()
    return cost(from: .west, to: .east, in: "T", rooms: rooms, recursion: recursion, cache: &cache)
}

struct Room {
    let name: Character
    let recursiveMap: Matrix<Character>
    let mundaneMapDistances: [Set<Direction>: Int]

    init(from string: any StringProtocol) {
        let parts = string.split(separator: "\n\n")

        precondition(parts.count == 3)

        // name
        let nameArray = parts[0].map { $0 }
        name = nameArray[6]

        // recursiveMap
        recursiveMap = Matrix(convertInputToMatrixOfCharacters(String(parts[1])))

        // mundaneMap
        let requestedRoutes: [Set<Direction>] = [
            [.east, .north], [.east, .west], [.east, .south],
            [.south, .north], [.south, .west],
            [.west, .north]
        ]

        mundaneMapDistances = requestedRoutes.reduce(into: [:]) { result, directionCombination in
            let mundaneMap = Matrix(convertInputToMatrixOfCharacters(String(parts[2])))
            let directionCombinationArray = Array(directionCombination)
            result[directionCombination] = bfs(from: directionCombinationArray[0], to: directionCombinationArray[1], in: mundaneMap)
        }
    }
}

struct CacheEntry: Hashable {
    let roomName: Character
    let recursion: Int
}

func cost(from: Direction, to: Direction, in roomName: Character, rooms: [Room], recursion: Int, cache: inout [CacheEntry: [Set<Direction>: Int]]) -> Int? {
    guard let room = rooms.first(where: { $0.name == roomName } ) else {
        return nil
    }

    if recursion == 0 {
        return room.mundaneMapDistances[Set([from, to])]
    }

    
    let roomCosts = roomCosts(room: roomName, rooms: rooms, recursion: recursion, cache: &cache)
    cache[CacheEntry(roomName: roomName, recursion: recursion)] = roomCosts

    if let result = roomCosts[[from, to]] {
        return result
    }

    return nil
}

func roomCosts(room: Character, rooms: [Room], recursion: Int, cache: inout [CacheEntry: [Set<Direction>: Int]]) -> [Set<Direction>: Int] {
    let entry = CacheEntry(roomName: room, recursion: recursion)
    if let cachedCost = cache[entry] {
        return cachedCost
    }

    var result = [Set<Direction>: Int]()

    for entryPoint in Direction.allCases {
        let map = dijkstraMap(entryPoint: entryPoint, roomName: room, rooms: rooms, recursion: recursion, cache: &cache)
        for exitPoint in map {
            if let existingResult = result[[entryPoint, exitPoint.key]] {
                result[[entryPoint, exitPoint.key]] = min(existingResult, exitPoint.value)
            } else {
                result[[entryPoint, exitPoint.key]] = exitPoint.value
            }
        }
    }

    cache[entry] = result

    return result
}

func dijkstraMap(entryPoint: Direction, roomName: Character, rooms: [Room], recursion: Int, cache: inout [CacheEntry: [Set<Direction>: Int]]) -> [Direction: Int] {
    guard let room = rooms.first(where: { $0.name == roomName }) else {
        return [:]
    }


    struct Entry: Hashable {
        let entryPoint: Direction
        let localPosition: Vector
    }

    let startEntry = Entry(entryPoint: entryPoint, localPosition: entryPoint.coordinate(in: room.recursiveMap))

    var distances = [startEntry: 0]
    var queue = PriorityQueue<(Entry, Int)> {
        $0.1 < $1.1
    }
    queue.push((startEntry, 0))

    while queue.isEmpty == false {
        let (entry, currentDistance) = queue.pop()!

        if let roomToCheck = rooms.first(where: { room.recursiveMap.safeRetrieveValue(at: entry.localPosition) == $0.name } ) {
            // iterate through all directions except the entry one
            for direction in Direction.allCases where direction != entry.entryPoint {
                if let cost = cost(from: entry.entryPoint, to: direction, in: roomToCheck.name, rooms: rooms, recursion: recursion - 1, cache: &cache) {
                    let newPosition = entry.localPosition + direction.offset
                    let updatedEntry = Entry(entryPoint: direction.inverse, localPosition: newPosition)
                    let updatedDistance = cost + currentDistance + (room.recursiveMap.isCoordinateWithinMap(newPosition) ? 1 : 0)
                    if updatedDistance < distances[updatedEntry, default: Int.max] {
                        distances[updatedEntry] = updatedDistance
                        queue.push((updatedEntry, updatedDistance))
                    }
                }
            }
        }
    }

    let width = room.recursiveMap.width
    let height = room.recursiveMap.height
    let middleY = height / 2
    let middleX = width / 2
    var allExits: [Direction: Vector] = [
        .west: Vector(x: -1, y: middleY),
        .east: Vector(x: width, y: middleY),
        .north: Vector(x: middleX, y: -1),
        .south: Vector(x: middleX, y: height)
    ]

    allExits.removeValue(forKey: entryPoint)

    let relevantDistances = distances.filter { distance in
        allExits.contains {
            distance.key.localPosition == $0.1
        }
    }

    let collapsedDistances = relevantDistances
        .reduce(into: [Direction: Int]()) { result, entry in
            if let existingValue = result[entry.key.entryPoint] {
                result[entry.key.entryPoint] = min(entry.value, existingValue)
            } else {
                result[entry.key.entryPoint] = entry.value
            }
    }

    let invertedCollapsedDistances = collapsedDistances
        .reduce(into: [Direction: Int]()) { result, entry in
            result[entry.key.inverse] = entry.value
        }


    return invertedCollapsedDistances

    func printDijkstra(_ map: [Entry: Int]) {
        for y in 0 ..< 10{
            var line = "|"
            for x in 0 ..< 10 {
                if let value = map.first(where: { $0.key.localPosition == Vector(x: x, y: y) } ) {
                    line += "*|"
                } else {
                    line += " |"
                }

            }
            print(line)
        }
    }
}

enum Direction: Hashable, CaseIterable {
    case north
    case east
    case south
    case west

    var inverse: Direction {
        switch self {

        case .north:
            return .south
        case .east:
            return .west
        case .south:
            return .north
        case .west:
            return .east
        }
    }

    var offset: Vector {
        switch self {

        case .north:
            return .down
        case .east:
            return .right
        case .south:
            return .up
        case .west:
            return .left
        }
    }

    func coordinate(in map: Matrix<Character>) -> Vector {
        switch self {

        case .north:
            return Vector(x: map.width / 2, y: 0)
        case .east:
            return Vector(x: map.width - 1, y: map.height / 2)
        case .south:
            return Vector(x: map.width / 2, y: map.height - 1)
        case .west:
            return Vector(x: 0, y: map.height / 2)
        }
    }
}

extension Vector {
    var neighbourDirection: Direction {
        switch self {
        case Vector(x: -1, y: 0): return .west
        case Vector(x: 1, y: 0): return .east
        case Vector(x: 0, y: -1): return .north
        case Vector(x: 0, y: 1): return .south
        default:
            fatalError("Only call this on unit vectors")
        }
    }
}

func bfs(from: Direction, to: Direction, in map: Matrix<Character>) -> Int? {
    let fromCoordinate =  from.coordinate(in: map)
    let toCoordinate =  to.coordinate(in: map)

    var queue = [(fromCoordinate, 0)]
    var visited = Set<Vector>()
    while queue.isEmpty == false {
        let (currentCoordinate, distance) = queue.removeFirst()

        if currentCoordinate == toCoordinate {
            return distance
        }

        for neighbour in currentCoordinate.neighbours {
            if map.isCoordinateWithinMap(neighbour) && visited.contains(neighbour) == false && map[neighbour] != "#" {
                queue.append((neighbour, distance + 1))
                visited.insert(neighbour)
            }
        }
    }

    return nil
}

func inputToRooms(_ string: String) -> [Room] {
    let roomStrings = string.split(separator: "\n\n\n")

    return roomStrings.compactMap { Room(from: $0) }
}
