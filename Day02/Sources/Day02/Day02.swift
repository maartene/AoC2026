func part1(_ input: String) -> Int? {
    calculateDistance(waypoints: input.compactMap { Color.make($0) })
}

func part2(_ input: String) -> Int? {
    let optimizedProgram = rearrange(input)
    return calculateDistance(waypoints: optimizedProgram.compactMap { Color.make($0) })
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

func rearrange(_ input: String) -> String {
    var characters = input.compactMap{ Color.make($0) }

    var result = ""
    var currentCharacter = Color.r
    while characters.isEmpty == false {
        currentCharacter = currentCharacter.searchPriority.first {
            characters.contains($0)
        }!
        result += String(currentCharacter.character)
        let characterToRemoveIndex = characters.firstIndex(of: currentCharacter)
        characters.remove(at: characterToRemoveIndex!)
    }

    return result
}

enum Color {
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

    var character: Character {
        switch self {
        case .r: return "r"
        case .o: return "o"
        case .y: return "y"
        case .g: return "g"
        case .b: return "b"
        case .v: return "v"
        }
    }

    static let searchPriority: [Color: [Color]] = [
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

    struct PathCombination: Hashable {
        let from: Color
        let to: Color
    }

    static let distanceMap = [
        PathCombination(from: .r, to: .o): 1,
        PathCombination(from: .r, to: .y): 2,
        PathCombination(from: .r, to: .g): 3,
        PathCombination(from: .r, to: .b): 4,
        PathCombination(from: .r, to: .v): 5,
        PathCombination(from: .r, to: .r): 6,

        PathCombination(from: .o, to: .y): 1,
        PathCombination(from: .o, to: .g): 2,
        PathCombination(from: .o, to: .b): 3,
        PathCombination(from: .o, to: .v): 4,
        PathCombination(from: .o, to: .r): 5,
        PathCombination(from: .o, to: .o): 6,

        PathCombination(from: .y, to: .g): 1,
        PathCombination(from: .y, to: .b): 2,
        PathCombination(from: .y, to: .v): 3,
        PathCombination(from: .y, to: .r): 4,
        PathCombination(from: .y, to: .o): 5,
        PathCombination(from: .y, to: .y): 6,

        PathCombination(from: .g, to: .b): 1,
        PathCombination(from: .g, to: .v): 2,
        PathCombination(from: .g, to: .r): 3,
        PathCombination(from: .g, to: .o): 4,
        PathCombination(from: .g, to: .y): 5,
        PathCombination(from: .g, to: .g): 6,

        PathCombination(from: .b, to: .v): 1,
        PathCombination(from: .b, to: .r): 2,
        PathCombination(from: .b, to: .o): 3,
        PathCombination(from: .b, to: .y): 4,
        PathCombination(from: .b, to: .g): 5,
        PathCombination(from: .b, to: .b): 6,

        PathCombination(from: .v, to: .r): 1,
        PathCombination(from: .v, to: .o): 2,
        PathCombination(from: .v, to: .y): 3,
        PathCombination(from: .v, to: .g): 4,
        PathCombination(from: .v, to: .b): 5,
        PathCombination(from: .v, to: .v): 6,
    ]

    func distanceTo(_ color: Color) -> Int {
        Self.distanceMap[PathCombination(from: self, to: color)]!
    }
}
