import Shared
import Testing

@Suite struct PriorityQueueTests {
    @Test func `pops elements in order defined by the comparison closure`() {
        var minQueue = PriorityQueue<Int>([5, 1, 4, 2, 3], by: <)
        var maxQueue = PriorityQueue<Int>([5, 1, 4, 2, 3], by: >)

        #expect((0..<5).compactMap { _ in minQueue.pop() } == [1, 2, 3, 4, 5])
        #expect((0..<5).compactMap { _ in maxQueue.pop() } == [5, 4, 3, 2, 1])
        #expect(minQueue.pop() == nil)
    }

    @Test func `supports custom element types`() {
        var queue = PriorityQueue<(name: String, cost: Int)> { $0.cost < $1.cost }
        queue.push((name: "b", cost: 7))
        queue.push((name: "a", cost: 2))
        queue.push((name: "c", cost: 9))

        #expect(queue.peek?.name == "a")
        #expect(queue.count == 3)
        #expect([queue.pop(), queue.pop(), queue.pop()].map { $0?.name } == ["a", "b", "c"])
        #expect(queue.isEmpty)
    }
}
