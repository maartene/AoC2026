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

func minimumNumberOfSteps(rooms: [Room], recursion: Int) -> Int {
    let roomT = rooms.first { $0.name == "T" }!
    return cost(from: .west, to: .east, in: roomT, rooms: rooms, recursion: recursion)!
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

func cost(from: Direction, to: Direction, in room: Room, rooms: [Room], recursion: Int) -> Int? {
    if recursion == 0 {
        return room.mundaneMapDistances[Set([from, to])]
    }

    struct Entry: Hashable {
        let currentPosition: Vector
        let currentDirection: Direction
        let distance: Int
    }

    struct VisitedEntry: Hashable {
        let position: Vector
        let direction: Direction
        let connectingDirection: Direction
    }

    var distances = [VisitedEntry: Int]()

    var queue = PriorityQueue<Entry> {
        $0.distance < $1.distance
    }
    queue.push(Entry(currentPosition: from.coordinate(in: room.recursiveMap), currentDirection: from, distance: 0))

    let targetPosition = to.coordinate(in: room.recursiveMap)

    while queue.isEmpty == false {
        let entry = queue.pop()!

        print(recursion, queue.count, entry)

        if entry.currentPosition == targetPosition {
            return entry.distance
        }

        for direction in Direction.allCases {
            let neighbour = direction.offset + entry.currentPosition

            if room.recursiveMap.isCoordinateWithinMap(neighbour) {
                let newRoomName = room.recursiveMap[neighbour]
                let newRoom = rooms.first { $0.name == newRoomName }!

                let connections = newRoom.mundaneMapDistances.map { $0.key }
                    .filter {
                        $0.contains(direction)
                    }
                    .compactMap { $0.first
                        { connectionDirection in
                            connectionDirection != direction
                        }
                    }

                for connection in connections {
                    if let cost = cost(from: direction, to: connection, in: newRoom, rooms: rooms, recursion: recursion - 1) {
                        let visitedEntry = VisitedEntry(position: neighbour, direction: direction, connectingDirection: connection)
                        if distances[visitedEntry, default: Int.max] > entry.distance + cost {
                            //distances[visitedEntry] = entry.distance + cost
                            let entry = Entry(currentPosition: neighbour, currentDirection: direction, distance: entry.distance + cost)
                            queue.push(entry)
                        }
                    }
                }
            }
        }
    }

    return nil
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
            return .left
        case .west:
            return .up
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
