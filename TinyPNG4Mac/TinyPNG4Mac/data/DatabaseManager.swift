//
//  DatabaseManager.swift
//  TinyPNG4Mac
//
//  Created by Claude on 2025/01/27.
//

import Foundation
import GRDB

class DatabaseManager {
    static let shared = DatabaseManager()

    private var dbQueue: DatabaseQueue?

    private init() {}

    func initialize() {
        do {
            let fileManager = FileManager.default
            let appSupportURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
            let appDirectory = appSupportURL.appendingPathComponent("com.kyleduo.TinyPNG4Mac", isDirectory: true)

            if !fileManager.fileExists(atPath: appDirectory.path) {
                try fileManager.createDirectory(at: appDirectory, withIntermediateDirectories: true)
            }

            let dbURL = appDirectory.appendingPathComponent("compression_history.db")
            dbQueue = try DatabaseQueue(path: dbURL.path)

            try migrator.migrate(dbQueue!)

            print("Database initialized at: \(dbURL.path)")
        } catch {
            print("Failed to initialize database: \(error)")
        }
    }

    private var migrator: DatabaseMigrator {
        var migrator = DatabaseMigrator()

        migrator.registerMigration("v1") { db in
            try db.create(table: "compression_history") { t in
                t.autoIncrementedPrimaryKey("id")
                t.column("originPath", .text).notNull()
                t.column("originMD5", .text).notNull()
                t.column("compressedAt", .datetime).notNull().defaults(sql: "CURRENT_TIMESTAMP")
            }

            try db.create(index: "idx_origin_path", on: "compression_history", columns: ["originPath"])
            try db.create(index: "idx_origin_md5", on: "compression_history", columns: ["originMD5"])
        }

        return migrator
    }

    func getDbQueue() -> DatabaseQueue? {
        return dbQueue
    }
}
