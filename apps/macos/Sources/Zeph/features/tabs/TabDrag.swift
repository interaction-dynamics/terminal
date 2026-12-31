import AppKit

/// A tab being dragged to another place in its list (specs/02-look.md). The
/// sidebar and the top bar share it: positions are along the list, so y in the
/// sidebar and x in the top bar.
struct TabDrag {
    /// How far the pointer moves before a click becomes a drag.
    static let threshold: CGFloat = 4

    /// The dragged tab's `Item.id`: its index changes as it moves.
    let id: String
    private let start: CGFloat
    /// From the tab's leading edge to where the pointer took it.
    private let grab: CGFloat
    private var pointer: CGFloat
    /// The pointer went past the threshold: the tab follows it.
    private(set) var moving = false

    init(id: String, pointer: CGFloat, edge: CGFloat) {
        self.id = id
        start = pointer
        grab = pointer - edge
        self.pointer = pointer
    }

    mutating func move(to pointer: CGFloat) {
        self.pointer = pointer
        if abs(pointer - start) >= Self.threshold { moving = true }
    }

    /// Where the dragged tab is drawn: under the pointer, within the slots in `range`.
    func edge(in range: ClosedRange<Int>, slots: TabSlots) -> CGFloat {
        min(max(pointer - grab, slots.edge(range.lowerBound)), slots.edge(range.upperBound))
    }

    /// The slot the dragged tab covers most.
    func slot(in range: ClosedRange<Int>, slots: TabSlots) -> Int {
        guard slots.stride > 0 else { return range.lowerBound }
        let nearest = Int(((edge(in: range, slots: slots) - slots.origin) / slots.stride).rounded())
        return min(max(nearest, range.lowerBound), range.upperBound)
    }

    /// The places tab `i` can take: pinned tabs stay among the pinned ones, the
    /// others among themselves. Nil for the Settings tab, which stays last.
    static func range(of i: Int, in items: [TabBarView.Item]) -> ClosedRange<Int>? {
        guard items.indices.contains(i), items[i].hasMenu else { return nil }
        let group = items.indices.filter { items[$0].hasMenu && items[$0].pinned == items[i].pinned }
        return group.first!...group.last!
    }
}

/// Evenly spaced places in a tab list.
struct TabSlots {
    var origin: CGFloat
    var stride: CGFloat

    func edge(_ i: Int) -> CGFloat { origin + CGFloat(i) * stride }
}
