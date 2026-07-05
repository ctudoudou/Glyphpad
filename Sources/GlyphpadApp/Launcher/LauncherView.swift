import SwiftUI
import GlyphpadCore

struct LauncherView: View {
    @ObservedObject var settingsController: LauncherSettingsController
    let onDismiss: () -> Void

    @StateObject private var library = ApplicationLibrary()
    @State private var searchText = ""
    @State private var openFolder: FolderRecord?
    @State private var isBackdropPresented = false
    @State private var isContentPresented = false
    @State private var currentPageID: Int? = 0
    @State private var launcherItemFrames: [String: CGRect] = [:]
    @State private var dragState: LauncherInternalDragState?
    @State private var suppressFolderOpen = false

    private var searchQuery: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var filteredItems: [LauncherItem] {
        let query = searchQuery
        guard !query.isEmpty else {
            return library.launcherItems
        }

        var matchedItems: [LauncherItem] = []
        var usedItemIDs = Set<String>()

        for item in library.launcherItems {
            switch item {
            case .app(let app):
                if app.matchesSearch(query) {
                    appendSearchResult(.app(app), to: &matchedItems, usedItemIDs: &usedItemIDs)
                }
            case .folder(let folder):
                if folder.name.localizedCaseInsensitiveContains(query) {
                    appendSearchResult(.folder(folder), to: &matchedItems, usedItemIDs: &usedItemIDs)
                }

                for app in library.apps(in: folder) where app.matchesSearch(query) {
                    appendSearchResult(.app(app), to: &matchedItems, usedItemIDs: &usedItemIDs)
                }
            }
        }

        return matchedItems
    }

    private func appendSearchResult(
        _ item: LauncherItem,
        to items: inout [LauncherItem],
        usedItemIDs: inout Set<String>
    ) {
        guard usedItemIDs.insert(item.id).inserted else {
            return
        }
        items.append(item)
    }

    private func allowsInternalDrag(item: LauncherItem, sourceFolderID: UUID?) -> Bool {
        if sourceFolderID != nil {
            return true
        }

        return library.launcherItems.contains { $0.id == item.id }
    }

    private func gridColumns(for settings: LauncherSettings) -> [GridItem] {
        Array(
            repeating: GridItem(.fixed(settings.tileWidth), spacing: settings.horizontalSpacing, alignment: .top),
            count: settings.clampedColumns
        )
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                DesktopBackdrop(settings: settingsController.settings)
                    .onTapGesture {
                        dismiss()
                    }
                    .opacity(isBackdropPresented ? 1 : 0)

                VStack(spacing: 34) {
                    SearchField(
                        text: $searchText,
                        onSubmit: activateFirstSearchResult
                    )
                        .padding(.top, max(42, proxy.safeAreaInsets.top + 28))

                    launcherContent(maxSize: proxy.size)

                    pageIndicator(settings: settingsController.settings.fitting(maxSize: proxy.size))
                        .padding(.bottom, max(28, proxy.safeAreaInsets.bottom + 18))
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
                .opacity(isContentPresented ? 1 : 0)
                .scaleEffect(isContentPresented ? 1 : 1.018)
                .blur(radius: isContentPresented ? 0 : 2)
                .compositingGroup()
                .allowsHitTesting(openFolder == nil && !suppressFolderOpen)

                if let folder = openFolder {
                    FolderOverlay(
                        folder: folder,
                        apps: library.apps(in: folder),
                        settings: settingsController.settings.fitting(maxSize: proxy.size),
                        rename: { name in
                            library.rename(folder: folder, name: name)
                            if openFolder?.id == folder.id {
                                openFolder = library.folder(id: folder.id)
                            }
                        },
                        launch: { app in
                            library.launch(app)
                            dismiss()
                        },
                        activeDragItemID: dragState?.item.id,
                        onInternalDragChanged: updateInternalDrag,
                        onInternalDragEnded: finishInternalDrag,
                        close: closeOpenFolder
                    )
                    .zIndex(10)
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
                }

                if let dragState {
                    let visualState = dragVisualState(for: dragState.settings)
                    LauncherDragPreview(
                        item: dragState.item,
                        settings: dragState.settings,
                        library: library,
                        isMergeCandidate: visualState.isMergeCandidate
                    )
                    .position(dragState.location)
                    .allowsHitTesting(false)
                    .transition(.opacity)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .coordinateSpace(name: "launcher-drag-space")
            .onPreferenceChange(LauncherItemFramePreferenceKey.self) { frames in
                launcherItemFrames = frames
            }
            .animation(.easeOut(duration: 0.18), value: openFolder?.id)
        }
        .ignoresSafeArea()
        .focusable()
        .onChange(of: searchText) { _, _ in
            currentPageID = 0
        }
        .onAppear {
            library.reload()
            DispatchQueue.main.async {
                withAnimation(LauncherPresentationAnimation.backdropIn) {
                    isBackdropPresented = true
                }
                withAnimation(LauncherPresentationAnimation.contentIn) {
                    isContentPresented = true
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .glyphpadLauncherWillDismiss)) { _ in
            withAnimation(LauncherPresentationAnimation.contentOut) {
                isContentPresented = false
                openFolder = nil
            }
            withAnimation(LauncherPresentationAnimation.backdropOut) {
                isBackdropPresented = false
            }
        }
        .onExitCommand {
            if openFolder != nil {
                closeOpenFolder()
            } else {
                dismiss()
            }
        }
    }

    @ViewBuilder
    private func launcherContent(maxSize: CGSize) -> some View {
        let settings = settingsController.settings.fitting(maxSize: maxSize)
        let dragVisualState = dragVisualState(for: settings)
        let maxGridWidth = min(
            maxSize.width - 96,
            CGFloat(settings.clampedColumns) * settings.tileWidth
                + CGFloat(settings.clampedColumns - 1) * settings.horizontalSpacing
        )
        let maxGridHeight = max(
            260,
            min(
                maxSize.height - 170,
                CGFloat(settings.clampedRows) * settings.tileHeight
                    + CGFloat(settings.clampedRows - 1) * settings.verticalSpacing
            )
        )

        if filteredItems.isEmpty {
            EmptySearchView()
                .frame(width: maxGridWidth, height: maxGridHeight)
        } else {
            let displayItems = visuallyOrderedItems(filteredItems, visualState: dragVisualState)
            switch settings.navigationMode {
            case .verticalScroll:
                ScrollView(.vertical, showsIndicators: false) {
                    ZStack(alignment: .top) {
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture {
                                dismiss()
                            }

                        LazyVGrid(columns: gridColumns(for: settings), spacing: settings.verticalSpacing) {
                            ForEach(displayItems) { item in
                                LauncherItemTile(
                                    item: item,
                                    settings: settings,
                                    library: library,
                                    openFolder: openLauncherFolder,
                                    launch: { app in
                                        library.launch(app)
                                        dismiss()
                                    },
                                    dragVisualState: dragVisualState,
                                    onInternalDragChanged: updateInternalDrag,
                                    onInternalDragEnded: finishInternalDrag
                                )
                            }
                        }
                        .padding(.vertical, 6)
                        .animation(
                            .spring(response: 0.24, dampingFraction: 0.78),
                            value: displayItems.map(\.id)
                        )
                    }
                }
                .frame(width: maxGridWidth, height: maxGridHeight)
                .clipped()
            case .horizontalPages:
                PagedLauncherGrid(
                    items: displayItems,
                    settings: settings,
                    maxGridWidth: maxGridWidth,
                    maxGridHeight: maxGridHeight,
                    library: library,
                    openFolder: openLauncherFolder,
                    dismiss: dismiss,
                    launch: { app in
                        library.launch(app)
                        dismiss()
                    },
                    currentPageID: $currentPageID,
                    dragVisualState: dragVisualState,
                    onInternalDragChanged: updateInternalDrag,
                    onInternalDragEnded: finishInternalDrag
                )
            }
        }
    }

    private func updateInternalDrag(
        item: LauncherItem,
        settings: LauncherSettings,
        location: CGPoint,
        sourceFolderID: UUID?
    ) {
        guard allowsInternalDrag(item: item, sourceFolderID: sourceFolderID) else {
            return
        }

        dragState = LauncherInternalDragState(
            item: item,
            settings: settings,
            location: location,
            sourceFolderID: sourceFolderID
        )
    }

    private func finishInternalDrag(
        item: LauncherItem,
        settings: LauncherSettings,
        location: CGPoint,
        sourceFolderID: UUID?
    ) {
        guard allowsInternalDrag(item: item, sourceFolderID: sourceFolderID) else {
            return
        }

        defer {
            withAnimation(.easeOut(duration: 0.12)) {
                dragState = nil
            }
        }

        guard let target = dragTarget(at: location), target.item.id != item.id else {
            if let sourceFolderID, item.isApp {
                withAnimation(.easeOut(duration: 0.16)) {
                    if library.moveAppOutOfFolder(
                        draggedItemID: item.id,
                        sourceFolderID: sourceFolderID
                    ) {
                        openFolder = library.folder(id: sourceFolderID)
                    }
                }
            }
            return
        }

        let localLocation = CGPoint(
            x: location.x - target.frame.minX,
            y: location.y - target.frame.minY
        )
        let shouldCreateFolder = item.isApp
            && target.item.isApp
            && isIconDrop(localLocation, settings: settings)
        let placement: LauncherDropPlacement = localLocation.x >= target.frame.width / 2 ? .after : .before

        withAnimation(.easeOut(duration: 0.16)) {
            let didDrop = library.handleInternalDrop(
                draggedItemID: item.id,
                sourceFolderID: sourceFolderID,
                targetItemID: target.item.id,
                shouldCreateFolder: sourceFolderID == nil && shouldCreateFolder,
                placement: placement
            )
            if didDrop, let sourceFolderID {
                openFolder = library.folder(id: sourceFolderID)
            }
        }
    }

    private func dragTarget(at location: CGPoint) -> (item: LauncherItem, frame: CGRect)? {
        let itemsByID = Dictionary(uniqueKeysWithValues: filteredItems.map { ($0.id, $0) })
        return launcherItemFrames
            .compactMap { id, frame -> (LauncherItem, CGRect)? in
                guard frame.contains(location), let item = itemsByID[id] else {
                    return nil
                }
                return (item, frame)
            }
            .min { lhs, rhs in
                lhs.1.area < rhs.1.area
            }
    }

    private func visuallyOrderedItems(
        _ items: [LauncherItem],
        visualState: LauncherDragVisualState
    ) -> [LauncherItem] {
        guard let activeItemID = visualState.activeItemID,
              let reorderTargetItemID = visualState.reorderTargetItemID,
              let placement = visualState.reorderPlacement,
              let sourceIndex = items.firstIndex(where: { $0.id == activeItemID }) else {
            return items
        }

        var orderedItems = items
        let activeItem = orderedItems.remove(at: sourceIndex)
        guard let targetIndex = orderedItems.firstIndex(where: { $0.id == reorderTargetItemID }) else {
            return items
        }

        let insertIndex: Int
        switch placement {
        case .before:
            insertIndex = targetIndex
        case .after:
            insertIndex = targetIndex + 1
        }

        orderedItems.insert(activeItem, at: min(max(insertIndex, 0), orderedItems.count))
        return orderedItems
    }

    private func dragVisualState(for settings: LauncherSettings) -> LauncherDragVisualState {
        guard let dragState else {
            return .inactive
        }

        guard let target = dragTarget(at: dragState.location), target.item.id != dragState.item.id else {
            return LauncherDragVisualState(
                activeItemID: dragState.item.id,
                mergeTargetItemID: nil,
                reorderTargetItemID: nil,
                reorderPlacement: nil
            )
        }

        let localLocation = CGPoint(
            x: dragState.location.x - target.frame.minX,
            y: dragState.location.y - target.frame.minY
        )
        let isMergeCandidate = dragState.sourceFolderID == nil
            && dragState.item.isApp
            && target.item.isApp
            && isIconDrop(localLocation, settings: settings)
        let placement: LauncherDropPlacement = localLocation.x >= target.frame.width / 2 ? .after : .before

        return LauncherDragVisualState(
            activeItemID: dragState.item.id,
            mergeTargetItemID: isMergeCandidate ? target.item.id : nil,
            reorderTargetItemID: isMergeCandidate ? nil : target.item.id,
            reorderPlacement: isMergeCandidate ? nil : placement
        )
    }

    private func isIconDrop(_ location: CGPoint, settings: LauncherSettings) -> Bool {
        let iconLeft = (settings.tileWidth - settings.clampedIconSize) / 2
        let iconRight = iconLeft + settings.clampedIconSize
        let iconBottom = settings.clampedIconSize
        return location.x >= iconLeft
            && location.x <= iconRight
            && location.y >= 0
            && location.y <= iconBottom
    }

    private func dismiss() {
        onDismiss()
    }

    private func activateFirstSearchResult() {
        guard !searchQuery.isEmpty, let firstItem = filteredItems.first else {
            return
        }

        switch firstItem {
        case .app(let app):
            library.launch(app)
            dismiss()
        case .folder(let folder):
            openLauncherFolder(folder)
        }
    }

    private func openLauncherFolder(_ folder: FolderRecord) {
        guard !suppressFolderOpen else {
            return
        }

        openFolder = folder
    }

    private func closeOpenFolder() {
        openFolder = nil
        suppressFolderOpen = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
            suppressFolderOpen = false
        }
    }

    @ViewBuilder
    private func pageIndicator(settings: LauncherSettings) -> some View {
        if settings.navigationMode == .horizontalPages {
            let pageSize = max(1, settings.clampedColumns * settings.clampedRows)
            let pageCount = max(1, Int(ceil(Double(filteredItems.count) / Double(pageSize))))
            PageDots(pageCount: pageCount, currentPageID: $currentPageID)
        } else {
            Color.clear.frame(width: 1, height: 8)
        }
    }
}
