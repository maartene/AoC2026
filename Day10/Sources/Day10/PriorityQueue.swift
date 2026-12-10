/// A binary-heap backed priority queue.
/// `areInIncreasingOrder(a, b)` returns `true` when `a` should be dequeued before `b`.
struct PriorityQueue<Element> {
    private var heap: [Element] = []
    private let areInIncreasingOrder: (Element, Element) -> Bool

    init(_ areInIncreasingOrder: @escaping (Element, Element) -> Bool) {
        self.areInIncreasingOrder = areInIncreasingOrder
    }

    init<S: Sequence>(_ elements: S, by areInIncreasingOrder: @escaping (Element, Element) -> Bool) where S.Element == Element {
        self.init(areInIncreasingOrder)
        elements.forEach { push($0) }
    }

    var isEmpty: Bool { heap.isEmpty }
    var count: Int { heap.count }
    var peek: Element? { heap.first }

    mutating func push(_ element: Element) {
        heap.append(element)
        siftUp(from: heap.count - 1)
    }

    @discardableResult
    mutating func pop() -> Element? {
        guard !heap.isEmpty else { return nil }
        heap.swapAt(0, heap.count - 1)
        let result = heap.removeLast()
        siftDown(from: 0)
        return result
    }

    private mutating func siftUp(from index: Int) {
        var child = index
        while child > 0 {
            let parent = (child - 1) / 2
            guard areInIncreasingOrder(heap[child], heap[parent]) else { return }
            heap.swapAt(child, parent)
            child = parent
        }
    }

    private mutating func siftDown(from index: Int) {
        var parent = index
        while true {
            let left = 2 * parent + 1
            let right = left + 1
            var candidate = parent
            if left < heap.count && areInIncreasingOrder(heap[left], heap[candidate]) { candidate = left }
            if right < heap.count && areInIncreasingOrder(heap[right], heap[candidate]) { candidate = right }
            guard candidate != parent else { return }
            heap.swapAt(parent, candidate)
            parent = candidate
        }
    }
}

extension PriorityQueue where Element: Comparable {
    /// Min-queue: smallest element is dequeued first.
    init() {
        self.init(<)
    }
}
