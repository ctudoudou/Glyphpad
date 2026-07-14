import Foundation
import GlyphpadCore
import GlyphpadStorage
import XCTest

final class SQLiteAppRepositoryTests: XCTestCase {
    func testUpsertAndFetchAppRecord() throws {
        let store = try makeStore()
        let repository = store.appRepository()
        let app = AppRecord(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
            bundleIdentifier: "com.example.editor",
            displayName: "Example Editor",
            executablePath: "/Applications/Example Editor.app",
            discoveredAt: Date(timeIntervalSince1970: 1_700_000_000),
            updatedAt: Date(timeIntervalSince1970: 1_700_000_100)
        )

        try repository.upsert(app)

        let fetched = try XCTUnwrap(repository.fetch(bundleIdentifier: "com.example.editor"))
        XCTAssertEqual(fetched, app)
    }

    func testUpsertUpdatesExistingBundleIdentifier() throws {
        let store = try makeStore()
        let repository = store.appRepository()
        let original = AppRecord(
            id: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!,
            bundleIdentifier: "com.example.notes",
            displayName: "Example Notes",
            executablePath: "/Applications/Example Notes.app",
            discoveredAt: Date(timeIntervalSince1970: 1_700_000_000),
            updatedAt: Date(timeIntervalSince1970: 1_700_000_000)
        )
        let updated = AppRecord(
            id: original.id,
            bundleIdentifier: original.bundleIdentifier,
            displayName: "Example Notes Pro",
            executablePath: "/Applications/Example Notes Pro.app",
            discoveredAt: original.discoveredAt,
            updatedAt: Date(timeIntervalSince1970: 1_700_000_500)
        )

        try repository.upsert(original)
        try repository.upsert(updated)

        let apps = try repository.fetchAll()
        XCTAssertEqual(apps, [updated])
    }

    func testFetchAllSortsByDisplayName() throws {
        let store = try makeStore()
        let repository = store.appRepository()

        try repository.upsert(AppRecord(bundleIdentifier: "com.example.zebra", displayName: "Zebra"))
        try repository.upsert(AppRecord(bundleIdentifier: "com.example.alpha", displayName: "Alpha"))

        let names = try repository.fetchAll().map(\.displayName)
        XCTAssertEqual(names, ["Alpha", "Zebra"])
    }

    func testHiddenStatePersistsAcrossMetadataUpsert() throws {
        let repository = try makeStore().appRepository()
        let original = AppRecord(
            bundleIdentifier: "com.example.hidden",
            displayName: "Hidden App",
            executablePath: "/Applications/Hidden App.app"
        )
        try repository.upsert(original)
        try repository.setHidden(true, bundleIdentifier: original.bundleIdentifier)

        try repository.upsert(
            AppRecord(
                bundleIdentifier: original.bundleIdentifier,
                displayName: "Renamed Hidden App",
                executablePath: "/Applications/Renamed Hidden App.app"
            )
        )

        let fetched = try XCTUnwrap(repository.fetch(bundleIdentifier: original.bundleIdentifier))
        XCTAssertTrue(fetched.isHidden)
        XCTAssertEqual(fetched.displayName, "Renamed Hidden App")
    }

    func testRestoreAllHiddenApps() throws {
        let repository = try makeStore().appRepository()
        try repository.upsert(AppRecord(bundleIdentifier: "com.example.one", displayName: "One"))
        try repository.upsert(AppRecord(bundleIdentifier: "com.example.two", displayName: "Two"))
        try repository.setHidden(true, bundleIdentifier: "com.example.one")
        try repository.setHidden(true, bundleIdentifier: "com.example.two")

        try repository.restoreAllHidden()

        XCTAssertTrue(try repository.fetchAll().allSatisfy { !$0.isHidden })
    }

    func testMigrationAddsHiddenStateToExistingAppsTable() throws {
        let path = temporaryDatabasePath()
        try createLegacyAppsTable(at: path)

        let repository = try GlyphpadStore(path: path).appRepository()
        let migrated = try XCTUnwrap(repository.fetch(bundleIdentifier: "com.example.legacy"))

        XCTAssertFalse(migrated.isHidden)
        try repository.setHidden(true, bundleIdentifier: migrated.bundleIdentifier)
        XCTAssertTrue(try XCTUnwrap(repository.fetch(bundleIdentifier: migrated.bundleIdentifier)).isHidden)
    }

    private func makeStore() throws -> GlyphpadStore {
        try GlyphpadStore(path: temporaryDatabasePath())
    }

    private func temporaryDatabasePath() -> String {
        FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension("sqlite")
            .path
    }

    private func createLegacyAppsTable(at path: String) throws {
        let database = try SQLiteDatabase(path: path)
        try database.execute(
            """
            CREATE TABLE apps (
                id TEXT PRIMARY KEY NOT NULL,
                bundle_identifier TEXT NOT NULL UNIQUE,
                display_name TEXT NOT NULL,
                executable_path TEXT,
                category_id TEXT,
                discovered_at TEXT NOT NULL,
                updated_at TEXT NOT NULL
            );

            INSERT INTO apps (
                id, bundle_identifier, display_name, executable_path, category_id, discovered_at, updated_at
            ) VALUES (
                '33333333-3333-3333-3333-333333333333',
                'com.example.legacy',
                'Legacy App',
                '/Applications/Legacy App.app',
                NULL,
                '2023-11-14T22:13:20Z',
                '2023-11-14T22:13:20Z'
            );
            """
        )
    }
}
