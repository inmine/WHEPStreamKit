//
//  WHEPStreamNetworkMonitor.swift
//  WHEPStreamKit
//

import Foundation
import Network

/// 网络可达性监听器，基于 NWPathMonitor，供播放器重连策略使用。
public final class WHEPStreamNetworkMonitor: @unchecked Sendable {
    /// 全局共享实例
    public static let shared = WHEPStreamNetworkMonitor()

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.whepstreamkit.network-monitor")
    private var currentStatus: WHEPStreamNetworkStatus = .notReachable

    /// 网络状态变化回调（主线程）
    public var networkStatusDidChange: ((WHEPStreamNetworkStatus) -> Void)?

    private init() {
        startMonitoring()
    }

    private func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            guard let self else { return }
            let newStatus: WHEPStreamNetworkStatus
            if path.status == .satisfied {
                if path.usesInterfaceType(.wifi) {
                    newStatus = .reachableViaWiFi
                } else if path.usesInterfaceType(.cellular) {
                    newStatus = .reachableViaWWAN
                } else {
                    newStatus = .reachableViaWiFi
                }
            } else {
                newStatus = .notReachable
            }
            if self.currentStatus != newStatus {
                self.currentStatus = newStatus
                DispatchQueue.main.async {
                    self.networkStatusDidChange?(newStatus)
                }
            }
        }
        monitor.start(queue: queue)
    }

    /// 当前网络状态
    public var currentReachabilityStatus: WHEPStreamNetworkStatus { currentStatus }

    /// 当前是否有可用网络
    public var isReachable: Bool { currentStatus.isReachable }
}
