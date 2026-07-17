//
//  WHEPStreamNetworkStatus.swift
//  WHEPStreamKit
//

import Foundation

/// 网络可达性状态，用于重连策略与 UI 提示。
public enum WHEPStreamNetworkStatus: Equatable, Sendable {
    /// 无网络
    case notReachable
    /// Wi-Fi 可用
    case reachableViaWiFi
    /// 蜂窝网络可用
    case reachableViaWWAN

    /// 当前是否有可用网络
    public var isReachable: Bool {
        self != .notReachable
    }
}
