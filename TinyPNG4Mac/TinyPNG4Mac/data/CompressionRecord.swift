//
//  CompressionRecord.swift
//  TinyPNG4Mac
//
//  Created by Claude on 2025/01/27.
//

import Foundation
import GRDB

struct CompressionRecord: Codable, FetchableRecord, PersistableRecord {
    var id: Int64?
    var originPath: String
    var originMD5: String
    var compressedAt: Date

    static let databaseTableName = "compression_history"

    init(originPath: String, originMD5: String, compressedAt: Date = Date()) {
        self.originPath = originPath
        self.originMD5 = originMD5
        self.compressedAt = compressedAt
    }
}
