//
//  Data+LittleEndian.swift
//  PromptBuddy
//

import Foundation

nonisolated extension Data {
    /// Appends an integer in little-endian byte order, as binary formats like ZIP expect.
    mutating func append<Value: FixedWidthInteger>(littleEndian value: Value) {
        Swift.withUnsafeBytes(of: value.littleEndian) { append(contentsOf: $0) }
    }
}
