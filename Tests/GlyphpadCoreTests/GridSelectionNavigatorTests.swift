import Testing
@testable import GlyphpadCore

@Test func gridSelectionStartsAtFirstItem() {
    #expect(GridSelectionNavigator.nextIndex(
        currentIndex: nil,
        itemCount: 8,
        columns: 4,
        direction: .right
    ) == 0)
}

@Test func gridSelectionMovesHorizontallyAndClamps() {
    #expect(GridSelectionNavigator.nextIndex(
        currentIndex: 2,
        itemCount: 8,
        columns: 4,
        direction: .right
    ) == 3)
    #expect(GridSelectionNavigator.nextIndex(
        currentIndex: 0,
        itemCount: 8,
        columns: 4,
        direction: .left
    ) == 0)
}

@Test func gridSelectionMovesVerticallyAndClampsPartialRow() {
    #expect(GridSelectionNavigator.nextIndex(
        currentIndex: 1,
        itemCount: 10,
        columns: 4,
        direction: .down
    ) == 5)
    #expect(GridSelectionNavigator.nextIndex(
        currentIndex: 7,
        itemCount: 10,
        columns: 4,
        direction: .down
    ) == 9)
    #expect(GridSelectionNavigator.nextIndex(
        currentIndex: 2,
        itemCount: 10,
        columns: 4,
        direction: .up
    ) == 0)
}

@Test func emptyGridHasNoSelection() {
    #expect(GridSelectionNavigator.nextIndex(
        currentIndex: nil,
        itemCount: 0,
        columns: 4,
        direction: .down
    ) == nil)
}
