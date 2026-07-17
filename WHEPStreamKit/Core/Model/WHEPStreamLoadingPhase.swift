//
//  WHEPStreamLoadingPhase.swift
//  WHEPStreamKit
//

import Foundation

/// WHEP 流加载生命周期阶段，用于 UI 展示加载进度与状态文案。
public enum WHEPStreamLoadingPhase: Equatable, Sendable {
    /// 空闲，尚未开始播放
    case idle
    /// 正在初始化 WebRTC 环境（SSL、Factory 等）
    case initializing
    /// 正在创建 PeerConnection
    case creatingPeerConnection
    /// 正在创建 SDP Offer
    case creatingOffer
    /// 正在设置本地 SDP
    case settingLocalDescription
    /// 正在向 WHEP 服务端发送 Offer
    case sendingOffer
    /// 等待 WHEP 服务端返回 Answer
    case waitingAnswer
    /// 正在设置远端 SDP Answer
    case settingRemoteDescription
    /// ICE 候选收集中
    case gatheringICE
    /// ICE 连接建立中
    case connecting
    /// 已收到远端视频轨
    case receivingVideoTrack
    /// 已收到远端音频轨
    case receivingAudioTrack
    /// 首帧已渲染到画面
    case firstFrameRendered
    /// 流正在稳定播放
    case playing
    /// 正在重连，附带当前重试次数（从 1 开始）
    case reconnecting(attempt: Int)
    /// 已停止播放
    case stopped
    /// 加载或播放失败
    case failed(reason: String)

    /// 是否属于「加载中」阶段（尚未进入 playing）
    public var isLoading: Bool {
        switch self {
        case .idle, .stopped, .playing, .failed:
            return false
        default:
            return true
        }
    }

    /// 估算加载进度 0.0 ~ 1.0，便于进度条展示
    public var estimatedProgress: Double {
        switch self {
        case .idle: return 0
        case .initializing: return 0.05
        case .creatingPeerConnection: return 0.10
        case .creatingOffer: return 0.20
        case .settingLocalDescription: return 0.30
        case .sendingOffer: return 0.40
        case .waitingAnswer: return 0.55
        case .settingRemoteDescription: return 0.65
        case .gatheringICE: return 0.75
        case .connecting: return 0.85
        case .receivingVideoTrack: return 0.90
        case .receivingAudioTrack: return 0.92
        case .firstFrameRendered: return 0.97
        case .playing: return 1.0
        case .reconnecting: return 0.5
        case .stopped: return 0
        case .failed: return 0
        }
    }

    /// 阶段中文描述，可直接用于 UI
    public var localizedDescription: String {
        switch self {
        case .idle: return "等待播放"
        case .initializing: return "初始化中"
        case .creatingPeerConnection: return "建立连接"
        case .creatingOffer: return "创建会话"
        case .settingLocalDescription: return "配置本地会话"
        case .sendingOffer: return "连接服务器"
        case .waitingAnswer: return "等待服务器响应"
        case .settingRemoteDescription: return "配置远端会话"
        case .gatheringICE: return "收集网络候选"
        case .connecting: return "连接中"
        case .receivingVideoTrack: return "接收视频"
        case .receivingAudioTrack: return "接收音频"
        case .firstFrameRendered: return "渲染首帧"
        case .playing: return "播放中"
        case .reconnecting(let attempt): return "重连中（第 \(attempt) 次）"
        case .stopped: return "已停止"
        case .failed(let reason): return "失败：\(reason)"
        }
    }
}
