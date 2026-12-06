import Shared

@main
struct App {
    static func main() {
        print("Part 1: ", part1(input) ?? "not implemented")
        print("Part 2: ", part2(input) ?? "not implemented")
    }
}

func part1(_ input: String) -> Int? {
    lampWithShortestTotalDistanceToAllOthers(input)
}

func part2(_ input: String) -> Int? {
    nil
}

func lampWithShortestTotalDistanceToAllOthers(_ input: String) -> Int {
    let connections = inputToConnections(input)
    print("Found \(connections.count) connections")
    let lamps = Set(connections.flatMap { $0 } )
    print("Found \(lamps.count) lamps")
    let distances = distances(connections: connections, lamps: lamps)

    var totalDistancesToAllOtherLamps = [Int: Int]()
    for lamp in lamps {
        let distancesForLamp = distances.filter { $0.key.contains(lamp) }
            .values
            .compactMap { $0 }
        totalDistancesToAllOtherLamps[lamp] = distancesForLamp.reduce(0, +)
    }

    return totalDistancesToAllOtherLamps.min {
        $0.value < $1.value
    }!.key
}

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

func distances(connections: Set<Set<Int>>, lamps: Set<Int>) -> [Set<Int>: Int] {
    var result = [Set<Int>: Int]()
    var lampCount = 0
    for lamp in lamps {
        lampCount += 1
        print("Calculating distances for lamp: \(lampCount) of \(lamps.count)")
        for otherLamp in lamps where lamp != otherLamp {
            //print("Calculating distance for lamp: \(lamp) to \(otherLamp)")
            let connection = Set([lamp, otherLamp])
            if result[connection] == nil {
                result[connection] = distanceBetween(start: lamp, destination: otherLamp, connections: connections, distances: &result)
            }
        }
    }

    return result
}

func distanceBetween(start: Int, destination: Int, connections: Set<Set<Int>>, distances: inout [Set<Int>: Int]) -> Int? {
    func neighbours(of lamp: Int, in connections: Set<Set<Int>>) -> [Int] {
        let neighbourConnections = connections.filter { $0.contains(lamp) }
        return neighbourConnections.flatMap { $0 }
            .filter { $0 != lamp }
    }

    if let distance = distances[Set([start, destination])] {
        return distance
    }

    var queue = [(start, 0)]
    var visited = Set<Int>()

    while queue.isEmpty == false {
        let (currentLamp, distance) = queue.removeFirst()
        distances[Set([start, currentLamp])] = distance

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


