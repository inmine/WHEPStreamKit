//
//  WHEPStreamPlayerDelegate.swift
//  WHEPStreamKit
//

import CoreGraphics
import Foundation
import WebRTC

/// WHEP 播放器 Swift 代理协议，提供完整的生命周期与状态回调。
/// Objective-C 项目请使用 `WHEPStreamPlayerDelegateObjC`。
public protocol WHEPStreamPlayerDelegate: AnyObject {
    /// 加载阶段变化
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didChangeLoadingPhase phase: WHEPStreamLoadingPhase)
    /// 加载进度变化（0.0 ~ 1.0）
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didUpdateLoadingProgress progress: Double)
    /// 运行时指标更新
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didUpdateMetrics metrics: WHEPStreamPlayerMetrics)
    /// 开始稳定播放
    func whepStreamPlayerDidStartPlaying(_ player: WHEPStreamPlayer)
    /// 流已停止
    func whepStreamPlayerDidStop(_ player: WHEPStreamPlayer)
    /// 视频尺寸变化
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didChangeVideoSize size: CGSize)
    /// 首帧已渲染
    func whepStreamPlayerDidRenderFirstFrame(_ player: WHEPStreamPlayer)
    /// 收到视频轨
    func whepStreamPlayerDidReceiveVideoTrack(_ player: WHEPStreamPlayer)
    /// 收到音频轨
    func whepStreamPlayerDidReceiveAudioTrack(_ player: WHEPStreamPlayer)
    /// 正在重连
    func whepStreamPlayer(_ player: WHEPStreamPlayer, isReconnecting attempt: Int, maxAttempts: Int)
    /// 重连失败（已达最大次数）
    func whepStreamPlayerDidReconnectFail(_ player: WHEPStreamPlayer)
    /// ICE 连接状态变化
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didChangeICEConnectionState state: RTCIceConnectionState)
    /// 信令状态变化
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didChangeSignalingState state: RTCSignalingState)
    /// PeerConnection 状态变化
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didChangePeerConnectionState state: RTCPeerConnectionState)
    /// ICE 收集状态变化
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didChangeICEGatheringState state: RTCIceGatheringState)
    /// WHEP Offer 已发送
    func whepStreamPlayerDidSendOffer(_ player: WHEPStreamPlayer)
    /// WHEP Answer 已收到
    func whepStreamPlayerDidReceiveAnswer(_ player: WHEPStreamPlayer)
    /// WHEP 资源 URL 已获取
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didObtainResourceURL url: String)
    /// 网络状态变化
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didChangeNetworkStatus status: WHEPStreamNetworkStatus)
    /// 静音状态变化
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didChangeMuted muted: Bool)
    /// 进入后台（码率已调整）
    func whepStreamPlayerDidEnterBackground(_ player: WHEPStreamPlayer)
    /// 即将进入前台（码率已恢复）
    func whepStreamPlayerWillEnterForeground(_ player: WHEPStreamPlayer)
    /// 加载或播放失败
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didFailWithReason reason: String)
}

public extension WHEPStreamPlayerDelegate {
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didChangeLoadingPhase phase: WHEPStreamLoadingPhase) {}
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didUpdateLoadingProgress progress: Double) {}
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didUpdateMetrics metrics: WHEPStreamPlayerMetrics) {}
    func whepStreamPlayerDidStartPlaying(_ player: WHEPStreamPlayer) {}
    func whepStreamPlayerDidStop(_ player: WHEPStreamPlayer) {}
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didChangeVideoSize size: CGSize) {}
    func whepStreamPlayerDidRenderFirstFrame(_ player: WHEPStreamPlayer) {}
    func whepStreamPlayerDidReceiveVideoTrack(_ player: WHEPStreamPlayer) {}
    func whepStreamPlayerDidReceiveAudioTrack(_ player: WHEPStreamPlayer) {}
    func whepStreamPlayer(_ player: WHEPStreamPlayer, isReconnecting attempt: Int, maxAttempts: Int) {}
    func whepStreamPlayerDidReconnectFail(_ player: WHEPStreamPlayer) {}
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didChangeICEConnectionState state: RTCIceConnectionState) {}
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didChangeSignalingState state: RTCSignalingState) {}
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didChangePeerConnectionState state: RTCPeerConnectionState) {}
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didChangeICEGatheringState state: RTCIceGatheringState) {}
    func whepStreamPlayerDidSendOffer(_ player: WHEPStreamPlayer) {}
    func whepStreamPlayerDidReceiveAnswer(_ player: WHEPStreamPlayer) {}
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didObtainResourceURL url: String) {}
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didChangeNetworkStatus status: WHEPStreamNetworkStatus) {}
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didChangeMuted muted: Bool) {}
    func whepStreamPlayerDidEnterBackground(_ player: WHEPStreamPlayer) {}
    func whepStreamPlayerWillEnterForeground(_ player: WHEPStreamPlayer) {}
    func whepStreamPlayer(_ player: WHEPStreamPlayer, didFailWithReason reason: String) {}
}
