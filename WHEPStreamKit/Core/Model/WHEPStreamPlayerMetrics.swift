//
//  WHEPStreamPlayerMetrics.swift
//  WHEPStreamKit
//

import CoreGraphics
import Foundation

/// 播放器运行时指标快照，可在任意回调中获取最新状态。
public struct WHEPStreamPlayerMetrics: Equatable, Sendable {
    /// 当前加载阶段
    public var loadingPhase: WHEPStreamLoadingPhase
    /// 估算加载进度 0.0 ~ 1.0
    public var loadingProgress: Double
    /// 当前视频尺寸（未收到视频时为 .zero）
    public var videoSize: CGSize
    /// 是否已有视频轨
    public var hasVideoTrack: Bool
    /// 是否已有音频轨
    public var hasAudioTrack: Bool
    /// 是否正在播放（首帧已渲染且未停止）
    public var isPlaying: Bool
    /// 是否正在重连
    public var isReconnecting: Bool
    /// 当前重试次数
    public var retryAttempt: Int
    /// 最大重试次数
    public var maxRetryAttempts: Int
    /// WHEP 资源 URL（Answer 成功后由 Location 头获得）
    public var whepResourceURL: String?
    /// 是否静音
    public var isMuted: Bool
    /// 当前网络状态
    public var networkStatus: WHEPStreamNetworkStatus

    public init(
        loadingPhase: WHEPStreamLoadingPhase = .idle,
        loadingProgress: Double = 0,
        videoSize: CGSize = .zero,
        hasVideoTrack: Bool = false,
        hasAudioTrack: Bool = false,
        isPlaying: Bool = false,
        isReconnecting: Bool = false,
        retryAttempt: Int = 0,
        maxRetryAttempts: Int = 3,
        whepResourceURL: String? = nil,
        isMuted: Bool = true,
        networkStatus: WHEPStreamNetworkStatus = .notReachable
    ) {
        self.loadingPhase = loadingPhase
        self.loadingProgress = loadingProgress
        self.videoSize = videoSize
        self.hasVideoTrack = hasVideoTrack
        self.hasAudioTrack = hasAudioTrack
        self.isPlaying = isPlaying
        self.isReconnecting = isReconnecting
        self.retryAttempt = retryAttempt
        self.maxRetryAttempts = maxRetryAttempts
        self.whepResourceURL = whepResourceURL
        self.isMuted = isMuted
        self.networkStatus = networkStatus
    }
}
