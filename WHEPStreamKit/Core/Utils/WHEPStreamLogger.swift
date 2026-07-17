//
//  WHEPStreamLogger.swift
//  WHEPStreamKit
//

import Foundation

/// 内部日志工具，可通过 `WHEPStreamLogger.handler` 注入自定义日志实现。
public enum WHEPStreamLogger {
    /// 日志回调，参数为 (级别, 消息)
    public static var handler: ((String, String) -> Void)?

    public static func debug(_ message: String) {
        handler?("debug", message)
    }

    public static func info(_ message: String) {
        handler?("info", message)
    }

    public static func warning(_ message: String) {
        handler?("warning", message)
    }

    public static func error(_ message: String) {
        handler?("error", message)
    }
}
