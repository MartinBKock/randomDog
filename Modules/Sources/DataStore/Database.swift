//
//  Database.swift
//  DataStore
//
//  Created by Martin Bergmann on 26/03/2026.
//

import Dependencies
import OSLog
import SQLiteData

private let logger =
    Logger(
        subsystem: "DataStore",
        category: "Database"
    )

public func appDatabase() throws -> any DatabaseWriter {
    let database = try createDatabase()
    try migrate(database)

    #if DEBUG
        try database.write { db in
//            try #sql("DELETE FROM randomDogs").execute(db)
            try RandomDog
                .update { update in
                    update.hasBeenShown = true
                }.execute(db)

//            try db.seedSampleData()
        }

    #endif
    return database
}

private func createDatabase() throws -> any DatabaseWriter {
    var configuration: Configuration = .init()
    configuration.foreignKeysEnabled = true

    #if DEBUG
        configuration.prepareDatabase { database in
            database.trace(options: .profile) { event in
                logger.debug("\(event.expandedDescription)")
            }
        }
    #endif

    @Dependency(\.context)
    var context

    switch context {
    case .live:
        return try DatabasePool(
            path: URL
                .documentsDirectory
                .appending(
                    component: "db.sqlite"
                )
                .path(),
            configuration: configuration
        )

    case .preview, .test:
        return try DatabaseQueue(
            configuration: configuration
        )
    }
}

private func migrate(
    _ database: any DatabaseWriter
) throws {
    var migrator = DatabaseMigrator()

    #if Debug
        migrator.eraseDatabaseOnSchemaChange = true
    #endif

    migrator.registerMigration("Create randomDogs table") { db in
        try db.execute(sql: """
            CREATE TABLE randomDogs (
                imageURLString TEXT PRIMARY KEY NOT NULL,
                isFavorite INTEGER NOT NULL,
                hasBeenShown INTEGER NOT NULL DEFAULT 0
            )
        """)
    }

    try migrator
        .migrate(
            database
        )
}

#if DEBUG
    public extension Database {
        func seedSampleData() throws {
            try seed {
                makeDog(from: "https://images.dog.ceo/breeds/corgi-cardigan/n02113186_6415.jpg")
            }
        }
    }
#endif

extension URL {
    init?(validated string: String) {
        guard let url = URL(string: string),
              url.scheme != nil,
              url.host != nil
        else {
            return nil
        }
        self = url
    }
}

func makeDog(from imageString: String, isFavorite: Bool = false) -> RandomDog? {
    guard let url = URL(validated: imageString) else { return nil }

    return RandomDog(isFavorite: isFavorite, imageURLString: url.absoluteString)
}
