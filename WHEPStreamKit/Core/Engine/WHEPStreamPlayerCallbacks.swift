//
//  WHEPStreamPlayerCallbacks.swift
//  WHEPStreamKit
//

import CoreGraphics
import Foundation
import WebRTC

/// 闭包形式的播放器回调集合，与 `WHEPStreamPlayerDelegate` 互补，便于 Swift 快速接入。
public struct WHEPStreamPlayerCallbacks {
    /// 加载阶段变化
    public var loadingPhaseDidChange: ((WHEPStreamLoadingPhase) -> Void)?
    /// 加载进度 0.0 ~ 1.0
    public var loadingProgressDidChange: ((Double) -> Void)?
    /// 指标快照更新
    public var metricsDidUpdate: ((WHEPStreamPlayerMetrics) -> Void)?
    /// 开始稳定播放
    public var streamPlaying: (() -> Void)?
    /// 流已停止
    public var streamStopped: (() -> Void)?
    /// 视频尺寸变化（兼容旧 API 命名）
    public var videoChangeSize: ((CGSize) -> Void)?
    /// 首帧渲染完成
    public var firstFrameRendered: (() -> Void)?
    /// 收到视频轨
    public var videoTrackReceived: (() -> Void)?
    /// 收到音频轨
    public var audioTrackReceived: (() -> Void)?
    /// 正在重连
    public var reconnecting: (() -> Void)?
    /// 重连失败
    public var reconnectFail: (() -> Void)?
    /// ICE 连接状态
    public var iceConnectionStateChanged: ((RTCIceConnectionState) -> Void)?
    /// 信令状态
    public var signalingStateChanged: ((RTCSignalingState) -> Void)?
    /// PeerConnection 状态
    public var peerConnectionStateChanged: ((RTCPeerConnectionState) -> Void)?
    /// ICE 收集状态
    public var iceGatheringStateChanged: ((RTCIceGatheringState) -> Void)?
    /// Offer 已发送
    public var offerSent: (() -> Void)?
    /// Answer 已收到
    public var answerReceived: (() -> Void)?
    /// 资源 URL 获取
    public var resourceURLObtained: ((String) -> Void)?
    /// 网络状态变化
    public var networkStatusChanged: ((WHEPStreamNetworkStatus) -> Void)?
    /// 静音变化
    public var mutedChanged: ((Bool) -> Void)?
    /// 进入后台
    public var didEnterBackground: (() -> Void)?
    /// 即将进入前台
    public var willEnterForeground: (() -> Void)?
    /// 失败
    public var didFail: ((String) -> Void)?

    public init() {}
}
