public enum GridNavigationDirection: String, Equatable, Sendable {
    case left
    case right
    case up
    case down
}

public enum GridSelectionNavigator {
    public static func nextIndex(
        currentIndex: Int?,
        itemCount: Int,
        columns: Int,
        direction: GridNavigationDirection
    ) -> Int? {
        guard itemCount > 0 else {
            return nil
        }

        guard let currentIndex, (0..<itemCount).contains(currentIndex) else {
            return 0
        }

        let columnCount = max(1, columns)
        switch direction {
        case .left:
            return max(0, currentIndex - 1)
        case .right:
            return min(itemCount - 1, currentIndex + 1)
        case .up:
            return max(0, currentIndex - columnCount)
        case .down:
            return min(itemCount - 1, currentIndex + columnCount)
        }
    }
}
