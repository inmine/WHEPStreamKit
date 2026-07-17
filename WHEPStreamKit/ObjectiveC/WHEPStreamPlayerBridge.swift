//
//  WHEPStreamPlayerBridge.swift
//  WHEPStreamKit
//

import UIKit
import WebRTC

/// Objective-C 桥接实现，将 Swift 播放器回调映射为 ObjC 代理方法。
@objcMembers
public final class WHEPStreamPlayerBridge: NSObject, WHEPStreamPlayerDelegate {
    @objc public weak var delegate: WHEPStreamPlayerDelegateObjC?
    @objc public let renderView: RTCMTLVideoView
    @objc public let whepURL: String
    @objc public weak var containerView: UIView? {
        didSet { player.containerView = containerView }
    }
    private var mutedStorage = true

    @objc(isMuted)
    public var muted: Bool {
        mutedStorage
    }

    @objc public private(set) var loadingPhase: WHEPStreamLoadingPhaseObjC = .idle
    @objc public var loadingProgress: Double { player.loadingPhase.estimatedProgress }
    @objc public var isPlaying: Bool { player.metrics.isPlaying }
    @objc public var isReconnecting: Bool { player.metrics.isReconnecting }
    @objc public var retryAttempt: Int { player.metrics.retryAttempt }
    @objc public var whepResourceURL: String? { player.metrics.whepResourceURL }

    private let player: WHEPStreamPlayer

    @objc public init(renderView: RTCMTLVideoView, whepURL: String) {
        self.renderView = renderView
        self.whepURL = whepURL
        self.player = WHEPStreamPlayer(
            renderView: renderView,
            whepURL: whepURL,
            configuration: .default
        )
        super.init()
        player.delegate = self
    }

    @objc public func play() {
        player.play()
    }

    @objc public func stop() {
        player.stop()
    }

    @objc(setMuted:)
    public func setMuted(_ muted: Bool) {
        mutedStorage = muted
        player.setMuted(muted)
    }

    @objc public func captureSnapshot() -> UIImage? {
        player.captureSnapshot()
    }

    public func whepStreamPlayer(_ player: WHEPStreamPlayer, didChangeLoadingPhase phase: WHEPStreamLoadingPhase) {
        loadingPhase = mapPhase(phase)
        delegate?.whepStreamPlayerBridge?(self, didChangeLoadingPhase: loadingPhase)
    }

    public func whepStreamPlayer(_ player: WHEPStreamPlayer, didUpdateLoadingProgress progress: Double) {
        delegate?.whepStreamPlayerBridge?(self, didUpdateLoadingProgress: progress)
    }

    public func whepStreamPlayerDidStartPlaying(_ player: WHEPStreamPlayer) {
        delegate?.whepStreamPlayerBridgeDidStartPlaying?(self)
    }

    public func whepStreamPlayerDidStop(_ player: WHEPStreamPlayer) {
        delegate?.whepStreamPlayerBridgeDidStop?(self)
    }

    public func whepStreamPlayer(_ player: WHEPStreamPlayer, didChangeVideoSize size: CGSize) {
        delegate?.whepStreamPlayerBridge?(self, didChangeVideoSize: size)
    }

    public func whepStreamPlayerDidRenderFirstFrame(_ player: WHEPStreamPlayer) {
        delegate?.whepStreamPlayerBridgeDidRenderFirstFrame?(self)
    }

    public func whepStreamPlayerDidReceiveVideoTrack(_ player: WHEPStreamPlayer) {
        delegate?.whepStreamPlayerBridgeDidReceiveVideoTrack?(self)
    }

    public func whepStreamPlayerDidReceiveAudioTrack(_ player: WHEPStreamPlayer) {
        delegate?.whepStreamPlayerBridgeDidReceiveAudioTrack?(self)
    }

    public func whepStreamPlayer(_ player: WHEPStreamPlayer, isReconnecting attempt: Int, maxAttempts: Int) {
        delegate?.whepStreamPlayerBridge?(self, isReconnectingAttempt: attempt, maxAttempts: maxAttempts)
    }

    public func whepStreamPlayerDidReconnectFail(_ player: WHEPStreamPlayer) {
        delegate?.whepStreamPlayerBridgeDidReconnectFail?(self)
    }

    public func whepStreamPlayerDidSendOffer(_ player: WHEPStreamPlayer) {
        delegate?.whepStreamPlayerBridgeDidSendOffer?(self)
    }

    public func whepStreamPlayerDidReceiveAnswer(_ player: WHEPStreamPlayer) {
        delegate?.whepStreamPlayerBridgeDidReceiveAnswer?(self)
    }

    public func whepStreamPlayer(_ player: WHEPStreamPlayer, didObtainResourceURL url: String) {
        delegate?.whepStreamPlayerBridge?(self, didObtainResourceURL: url)
    }

    public func whepStreamPlayer(_ player: WHEPStreamPlayer, didChangeNetworkStatus status: WHEPStreamNetworkStatus) {
        delegate?.whepStreamPlayerBridge?(self, didChangeNetworkStatus: mapNetworkStatus(status))
    }

    public func whepStreamPlayer(_ player: WHEPStreamPlayer, didChangeMuted muted: Bool) {
        mutedStorage = muted
        delegate?.whepStreamPlayerBridge?(self, didChangeMuted: muted)
    }

    public func whepStreamPlayerDidEnterBackground(_ player: WHEPStreamPlayer) {
        delegate?.whepStreamPlayerBridgeDidEnterBackground?(self)
    }

    public func whepStreamPlayerWillEnterForeground(_ player: WHEPStreamPlayer) {
        delegate?.whepStreamPlayerBridgeWillEnterForeground?(self)
    }

    public func whepStreamPlayer(_ player: WHEPStreamPlayer, didFailWithReason reason: String) {
        delegate?.whepStreamPlayerBridge?(self, didFailWithReason: reason)
    }

    private func mapPhase(_ phase: WHEPStreamLoadingPhase) -> WHEPStreamLoadingPhaseObjC {
        switch phase {
        case .idle: return .idle
        case .initializing: return .initializing
        case .creatingPeerConnection: return .creatingPeerConnection
        case .creatingOffer: return .creatingOffer
        case .settingLocalDescription: return .settingLocalDescription
        case .sendingOffer: return .sendingOffer
        case .waitingAnswer: return .waitingAnswer
        case .settingRemoteDescription: return .settingRemoteDescription
        case .gatheringICE: return .gatheringICE
        case .connecting: return .connecting
        case .receivingVideoTrack: return .receivingVideoTrack
        case .receivingAudioTrack: return .receivingAudioTrack
        case .firstFrameRendered: return .firstFrameRendered
        case .playing: return .playing
        case .reconnecting: return .reconnecting
        case .stopped: return .stopped
        case .failed: return .failed
        }
    }

    private func mapNetworkStatus(_ status: WHEPStreamNetworkStatus) -> WHEPStreamNetworkStatusObjC {
        switch status {
        case .notReachable:
            return WHEPStreamNetworkStatusObjC(rawValue: 0)!
        case .reachableViaWiFi:
            return WHEPStreamNetworkStatusObjC(rawValue: 1)!
        case .reachableViaWWAN:
            return WHEPStreamNetworkStatusObjC(rawValue: 2)!
        }
    }
}
