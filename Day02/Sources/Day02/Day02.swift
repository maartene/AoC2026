func part1(_ input: String) -> Int? {
    calculateDistance(waypoints: input.compactMap { Color.make($0) })
}

func part2(_ input: String) -> Int? {
    let optimizedProgram = rearrange(input)
    return calculateDistance(waypoints: optimizedProgram)
}

func calculateDistance(waypoints: [Color]) -> Int {
    var result = 0
    var currentWaypoint = Color.r
    for i in 0 ..< waypoints.count {
        let distance = currentWaypoint.distanceTo(waypoints[i])
        result += distance
        currentWaypoint = waypoints[i]
    }

    return result
}

func rearrange(_ input: String) -> [Color] {
    var waypoints = input.compactMap{ Color.make($0) }

    var result: [Color] = []
    var currentWaypoint = Color.r
    while waypoints.isEmpty == false {
        currentWaypoint = currentWaypoint.searchPriority.first {
            waypoints.contains($0)
        }!
        result.append(currentWaypoint)
        let waypointToRemoveIndex = waypoints.firstIndex(of: currentWaypoint)
        waypoints.remove(at: waypointToRemoveIndex!)
    }

    return result
}

enum Color: Int {
    case r, o, y, g, b, v

    static func make(_ character: Character) -> Color? {
        switch character {
        case "r": return .r
        case "o": return .o
        case "y": return .y
        case "g": return .g
        case "b": return .b
        case "v": return .v
        default: return nil
        }
    }

    private static let searchPriority: [Color: [Color]] = [
        .r: [.r, .v, .b, .g, .y, .o],
        .o: [.o, .r, .v, .b, .g, .y],
        .y: [.y, .o, .r, .v, .b, .g],
        .g: [.g, .y, .o, .r, .v, .b],
        .b: [.b, .g, .y, .o, .r, .v],
        .v: [.v, .b, .g, .y, .o, .r],
    ]

    var searchPriority: [Color] {
        Self.searchPriority[self, default: []]
    }

    func distanceTo(_ color: Color) -> Int {
        let difference = color.rawValue - self.rawValue

        if difference <= 0 {
            return difference + 6
        } else {
            return difference
        }
    }
}
