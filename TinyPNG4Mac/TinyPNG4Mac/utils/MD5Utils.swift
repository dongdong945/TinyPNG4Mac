//
//  MD5Utils.swift
//  TinyPNG4Mac
//
//  Created by Claude on 2025/01/27.
//

import CryptoKit
import Foundation

struct MD5Utils {
    private static let bufferSize = 1024 * 1024 // 1MB buffer

    static func md5(of url: URL) -> String? {
        guard let inputStream = InputStream(url: url) else {
            return nil
        }

        inputStream.open()
        defer { inputStream.close() }

        var hasher = Insecure.MD5()
        let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: bufferSize)
        defer { buffer.deallocate() }

        while inputStream.hasBytesAvailable {
            let bytesRead = inputStream.read(buffer, maxLength: bufferSize)
            if bytesRead > 0 {
                hasher.update(bufferPointer: UnsafeRawBufferPointer(start: buffer, count: bytesRead))
            } else if bytesRead < 0 {
                return nil
            } else {
                break
            }
        }

        let digest = hasher.finalize()
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}
