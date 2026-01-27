//
//  CompressionHistoryService.swift
//  TinyPNG4Mac
//
//  Created by Claude on 2025/01/27.
//

import Foundation
import GRDB

class CompressionHistoryService {
    static let shared = CompressionHistoryService()

    private init() {}

    func hasCompressedPath(_ path: String) -> Bool {
        guard let dbQueue = DatabaseManager.shared.getDbQueue() else {
            return false
        }

        do {
            return try dbQueue.read { db in
                try CompressionRecord.filter(Column("originPath") == path).fetchCount(db) > 0
            }
        } catch {
            print("Failed to check compressed path: \(error)")
            return false
        }
    }

    func hasCompressedMD5(_ md5: String) -> Bool {
        guard let dbQueue = DatabaseManager.shared.getDbQueue() else {
            return false
        }

        do {
            return try dbQueue.read { db in
                try CompressionRecord.filter(Column("originMD5") == md5).fetchCount(db) > 0
            }
        } catch {
            print("Failed to check compressed MD5: \(error)")
            return false
        }
    }

    func recordCompression(originPath: String, originMD5: String) {
        guard let dbQueue = DatabaseManager.shared.getDbQueue() else {
            return
        }

        do {
            try dbQueue.write { db in
                let record = CompressionRecord(originPath: originPath, originMD5: originMD5)
                try record.insert(db)
            }
            print("Compression recorded: path=\(originPath), md5=\(originMD5)")
        } catch {
            print("Failed to record compression: \(error)")
        }
    }

    func clearAllRecords() {
        guard let dbQueue = DatabaseManager.shared.getDbQueue() else {
            return
        }

        do {
            _ = try dbQueue.write { db in
                try CompressionRecord.deleteAll(db)
            }
            print("All compression records cleared")
        } catch {
            print("Failed to clear records: \(error)")
        }
    }

    func getRecordCount() -> Int {
        guard let dbQueue = DatabaseManager.shared.getDbQueue() else {
            return 0
        }

        do {
            return try dbQueue.read { db in
                try CompressionRecord.fetchCount(db)
            }
        } catch {
            print("Failed to get record count: \(error)")
            return 0
        }
    }
}
