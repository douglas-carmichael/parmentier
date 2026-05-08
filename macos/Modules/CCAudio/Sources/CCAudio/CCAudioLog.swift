import Foundation
import os

public enum CCAudioLog {
    private static let logger = Logger(subsystem: "net.dcarmichael.centralcomputer", category: "audio")
    public static func info(_ message: String) {
        logger.info("\(message, privacy: .public)")
    }
    public static func warn(_ message: String) {
        logger.warning("\(message, privacy: .public)")
    }
    public static func error(_ message: String) {
        logger.error("\(message, privacy: .public)")
    }
}
