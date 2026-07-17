//
//  WHEPStreamConfiguration.swift
//  WHEPStreamKit
//

import Foundation
@preconcurrency import WebRTC

/// WHEP 播放器全局配置，可在创建播放器前按需覆盖默认值。
public struct WHEPStreamConfiguration {
    /// 最大自动重连次数
    public var maxRetryAttempts: Int
    /// 连接稳定判定窗口（秒），窗口内 ICE 抖动不触发重连
    public var connectionStableDuration: TimeInterval
    /// 首次重连延迟（秒）
    public var firstReconnectDelay: TimeInterval
    /// 后续重连延迟（秒）
    public var subsequentReconnectDelay: TimeInterval
    /// 首帧播放回调延迟（秒），给渲染管线留出缓冲
    public var firstFramePlayingDelay: TimeInterval
    /// 网络恢复后触发重连的延迟（秒）
    public var networkRecoveryReconnectDelay: TimeInterval
    /// 进入后台时的最小/当前/最大码率（bps）
    public var backgroundMinBitrate: Int
    public var backgroundCurrentBitrate: Int
    public var backgroundMaxBitrate: Int
    /// 前台时的最小/当前/最大码率（bps）
    public var foregroundMinBitrate: Int
    public var foregroundCurrentBitrate: Int
    public var foregroundMaxBitrate: Int
    /// 首选视频编解码器
    public var preferredVideoCodec: RTCVideoCodecInfo
    /// STUN 服务器列表
    public var iceServerURLs: [String]
    /// WebRTC 日志级别
    public var webRTCLogLevel: RTCLoggingSeverity
    /// 默认是否静音
    public var defaultMuted: Bool
    /// 是否启用扬声器输出
    public var speakerEnabled: Bool

    public init(
        maxRetryAttempts: Int = 3,
        connectionStableDuration: TimeInterval = 5.0,
        firstReconnectDelay: TimeInterval = 1.0,
        subsequentReconnectDelay: TimeInterval = 6.0,
        firstFramePlayingDelay: TimeInterval = 0.5,
        networkRecoveryReconnectDelay: TimeInterval = 2.0,
        backgroundMinBitrate: Int = 300_000,
        backgroundCurrentBitrate: Int = 500_000,
        backgroundMaxBitrate: Int = 2_000_000,
        foregroundMinBitrate: Int = 500_000,
        foregroundCurrentBitrate: Int = 800_000,
        foregroundMaxBitrate: Int = 3_000_000,
        preferredVideoCodec: RTCVideoCodecInfo = RTCVideoCodecInfo.whepStreamH264Codec(),
        iceServerURLs: [String] = ["stun:stun.l.google.com:19302"],
        webRTCLogLevel: RTCLoggingSeverity = .error,
        defaultMuted: Bool = true,
        speakerEnabled: Bool = true
    ) {
        self.maxRetryAttempts = maxRetryAttempts
        self.connectionStableDuration = connectionStableDuration
        self.firstReconnectDelay = firstReconnectDelay
        self.subsequentReconnectDelay = subsequentReconnectDelay
        self.firstFramePlayingDelay = firstFramePlayingDelay
        self.networkRecoveryReconnectDelay = networkRecoveryReconnectDelay
        self.backgroundMinBitrate = backgroundMinBitrate
        self.backgroundCurrentBitrate = backgroundCurrentBitrate
        self.backgroundMaxBitrate = backgroundMaxBitrate
        self.foregroundMinBitrate = foregroundMinBitrate
        self.foregroundCurrentBitrate = foregroundCurrentBitrate
        self.foregroundMaxBitrate = foregroundMaxBitrate
        self.preferredVideoCodec = preferredVideoCodec
        self.iceServerURLs = iceServerURLs
        self.webRTCLogLevel = webRTCLogLevel
        self.defaultMuted = defaultMuted
        self.speakerEnabled = speakerEnabled
    }

    /// 默认配置
    public static let `default` = WHEPStreamConfiguration()
}
