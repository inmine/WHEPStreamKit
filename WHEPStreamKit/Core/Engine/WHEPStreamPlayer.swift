//
//  WHEPStreamPlayer.swift
//  WHEPStreamKit
//

import AVFoundation
import Foundation
import UIKit
import WebRTC

/// WHEP 协议 WebRTC 直播播放器，封装 Offer/Answer、ICE Trickle、自动重连与生命周期回调。
@objcMembers
public final class WHEPStreamPlayer: NSObject {
    /// Metal 视频渲染视图
    public let renderView: RTCMTLVideoView
    /// WHEP 拉流地址
    public let whepURL: String
    /// 外层容器视图（SwiftUI 布局时使用）
    public weak var containerView: UIView?
    /// 播放器配置
    public let configuration: WHEPStreamConfiguration
    /// 弱引用代理
    public weak var delegate: WHEPStreamPlayerDelegate?
    /// 闭包回调集合
    public var callbacks = WHEPStreamPlayerCallbacks()
    /// 是否静音
    public private(set) var isMuted: Bool
    /// 当前加载阶段
    public private(set) var loadingPhase: WHEPStreamLoadingPhase = .idle
    /// 当前运行时指标
    public private(set) var metrics = WHEPStreamPlayerMetrics()

    // MARK: - 兼容旧 API 的闭包属性

    /// 视频尺寸变化（兼容 GameWebRTCPlayer）
    public var videoChangeSizeCallback: ((CGSize) -> Void)? {
        get { callbacks.videoChangeSize }
        set { callbacks.videoChangeSize = newValue }
    }
    /// 开始播放（兼容 GameWebRTCPlayer）
    public var streamPlayingCallback: (() -> Void)? {
        get { callbacks.streamPlaying }
        set { callbacks.streamPlaying = newValue }
    }
    /// 流停止（兼容 GameWebRTCPlayer）
    public var streamStoppedCallback: (() -> Void)? {
        get { callbacks.streamStopped }
        set { callbacks.streamStopped = newValue }
    }
    /// 重连失败（兼容 GameWebRTCPlayer）
    public var reconnectFailCallback: (() -> Void)? {
        get { callbacks.reconnectFail }
        set { callbacks.reconnectFail = newValue }
    }
    /// 正在重连（兼容 GameWebRTCPlayer）
    public var reconnectingCallback: (() -> Void)? {
        get { callbacks.reconnecting }
        set { callbacks.reconnecting = newValue }
    }
    /// 加载阶段变化
    public var loadingPhaseDidChangeCallback: ((WHEPStreamLoadingPhase) -> Void)? {
        get { callbacks.loadingPhaseDidChange }
        set { callbacks.loadingPhaseDidChange = newValue }
    }
    /// 加载进度变化
    public var loadingProgressDidChangeCallback: ((Double) -> Void)? {
        get { callbacks.loadingProgressDidChange }
        set { callbacks.loadingProgressDidChange = newValue }
    }
    /// 指标更新
    public var metricsDidUpdateCallback: ((WHEPStreamPlayerMetrics) -> Void)? {
        get { callbacks.metricsDidUpdate }
        set { callbacks.metricsDidUpdate = newValue }
    }

    var exit = false
    var show = false
    var isForeground = false
    var retryAttempts = 0
    var connectionStableTime: Date?
    var isReconnecting = false
    var hasReceivedFirstFrame = false
    var currentVideoSize: CGSize = .zero

    var factory: RTCPeerConnectionFactory?
    var peerConnection: RTCPeerConnection?
    var remoteVideoTrack: RTCVideoTrack?
    var remoteAudioTrack: RTCAudioTrack?
    var whepResourceURL: String?
    private let reachability = WHEPStreamNetworkMonitor.shared

    /// 创建 WHEP 播放器
    /// - Parameters:
    ///   - renderView: Metal 渲染视图
    ///   - whepURL: WHEP 拉流 URL
    ///   - configuration: 可选配置，默认使用 `.default`
    public init(
        renderView: RTCMTLVideoView,
        whepURL: String,
        configuration: WHEPStreamConfiguration = .default
    ) {
        self.renderView = renderView
        self.whepURL = whepURL
        self.configuration = configuration
        self.isMuted = configuration.defaultMuted
        super.init()
        renderView.delegate = self
        updatePhase(.initializing)
        AVAudioSession.whepStreamSetSpeakerEnabled(configuration.speakerEnabled)
        RTCInitializeSSL()
        factory = RTCPeerConnectionFactory.whepStreamDefaultSetup(preferredCodec: configuration.preferredVideoCodec)
        RTCSetMinDebugLogLevel(configuration.webRTCLogLevel)
        addNotifications()
        setupNetworkMonitoring()
        publishMetrics()
        updatePhase(.idle)
        WHEPStreamLogger.info("WHEPStreamPlayer 初始化完成，URL: \(whepURL)")
    }

    deinit {
        cleanup()
    }

    /// 开始播放 WHEP 流
    public func play() {
        guard !exit else { return }
        updatePhase(.creatingPeerConnection)
        let mandatory: [String: String] = ["OfferToReceiveVideo": "true", "OfferToReceiveAudio": "true"]
        let constraints = RTCMediaConstraints(mandatoryConstraints: mandatory, optionalConstraints: nil)
        peerConnection?.delegate = nil
        guard let factory else {
            fail(with: "PeerConnectionFactory 未初始化")
            return
        }
        peerConnection = factory.peerConnection(
            with: RTCConfiguration.whepStreamConfiguration(from: configuration),
            constraints: constraints,
            delegate: self
        )
        updatePhase(.creatingOffer)
        peerConnection?.offer(for: constraints) { [weak self] offer, error in
            guard let self, !self.exit else { return }
            if let error {
                self.fail(with: "创建 Offer 失败: \(error.localizedDescription)")
                return
            }
            guard let offer else {
                self.fail(with: "Offer 为空")
                return
            }
            self.updatePhase(.settingLocalDescription)
            self.peerConnection?.setLocalDescription(offer) { err in
                if let err {
                    self.fail(with: "设置本地 SDP 失败: \(err.localizedDescription)")
                    return
                }
                self.sendWHEPOffer(offer.sdp)
            }
        }
    }

    /// 停止播放并释放资源
    public func stop() {
        guard !exit else { return }
        exit = true
        remoteAudioTrack?.isEnabled = false
        remoteVideoTrack?.remove(renderView)
        peerConnection?.delegate = nil
        peerConnection?.close()
        peerConnection = nil
        remoteVideoTrack = nil
        remoteAudioTrack = nil
        whepResourceURL = nil
        factory = nil
        RTCCleanupSSL()
        NotificationCenter.default.removeObserver(self)
        reachability.networkStatusDidChange = nil
        isReconnecting = false
        retryAttempts = 0
        hasReceivedFirstFrame = false
        updatePhase(.stopped)
        notifyStreamStopped()
        WHEPStreamLogger.info("WHEPStreamPlayer 已停止")
    }

    /// 设置静音
    public func setMuted(_ muted: Bool) {
        isMuted = muted
        remoteAudioTrack?.isEnabled = !muted
        publishMetrics()
        delegate?.whepStreamPlayer(self, didChangeMuted: muted)
        callbacks.mutedChanged?(muted)
    }

    /// 截取当前画面快照
    public func captureSnapshot() -> UIImage? {
        guard !exit else { return nil }
        return renderView.whepStreamCaptureScreenshot()
    }

    // MARK: - Internal

    func updatePhase(_ phase: WHEPStreamLoadingPhase) {
        loadingPhase = phase
        publishMetrics()
        delegate?.whepStreamPlayer(self, didChangeLoadingPhase: phase)
        callbacks.loadingPhaseDidChange?(phase)
        delegate?.whepStreamPlayer(self, didUpdateLoadingProgress: phase.estimatedProgress)
        callbacks.loadingProgressDidChange?(phase.estimatedProgress)
        WHEPStreamLogger.debug("加载阶段: \(phase.localizedDescription)")
    }

    func publishMetrics() {
        metrics = WHEPStreamPlayerMetrics(
            loadingPhase: loadingPhase,
            loadingProgress: loadingPhase.estimatedProgress,
            videoSize: currentVideoSize,
            hasVideoTrack: remoteVideoTrack != nil,
            hasAudioTrack: remoteAudioTrack != nil,
            isPlaying: hasReceivedFirstFrame && !exit && loadingPhase == .playing,
            isReconnecting: isReconnecting,
            retryAttempt: retryAttempts,
            maxRetryAttempts: configuration.maxRetryAttempts,
            whepResourceURL: whepResourceURL,
            isMuted: isMuted,
            networkStatus: reachability.currentReachabilityStatus
        )
        delegate?.whepStreamPlayer(self, didUpdateMetrics: metrics)
        callbacks.metricsDidUpdate?(metrics)
    }

    func fail(with reason: String) {
        updatePhase(.failed(reason: reason))
        delegate?.whepStreamPlayer(self, didFailWithReason: reason)
        callbacks.didFail?(reason)
        WHEPStreamLogger.error(reason)
    }

    func notifyStreamPlaying() {
        updatePhase(.playing)
        delegate?.whepStreamPlayerDidStartPlaying(self)
        callbacks.streamPlaying?()
    }

    func notifyStreamStopped() {
        delegate?.whepStreamPlayerDidStop(self)
        callbacks.streamStopped?()
    }

    func notifyReconnecting() {
        updatePhase(.reconnecting(attempt: retryAttempts))
        delegate?.whepStreamPlayer(self, isReconnecting: retryAttempts, maxAttempts: configuration.maxRetryAttempts)
        callbacks.reconnecting?()
    }

    private func addNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appDidEnterBackground),
            name: UIApplication.didEnterBackgroundNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appWillEnterForeground),
            name: UIApplication.willEnterForegroundNotification,
            object: nil
        )
    }

    @objc private func appDidEnterBackground() {
        isForeground = true
        peerConnection?.setBweMinBitrateBps(
            NSNumber(value: configuration.backgroundMinBitrate),
            currentBitrateBps: NSNumber(value: configuration.backgroundCurrentBitrate),
            maxBitrateBps: NSNumber(value: configuration.backgroundMaxBitrate)
        )
        delegate?.whepStreamPlayerDidEnterBackground(self)
        callbacks.didEnterBackground?()
    }

    @objc private func appWillEnterForeground() {
        if exit { return }
        isForeground = false
        guard let pc = peerConnection else { return }
        let state = pc.iceConnectionState
        pc.setBweMinBitrateBps(
            NSNumber(value: configuration.foregroundMinBitrate),
            currentBitrateBps: NSNumber(value: configuration.foregroundCurrentBitrate),
            maxBitrateBps: NSNumber(value: configuration.foregroundMaxBitrate)
        )
        retryAttempts = 0
        isReconnecting = false
        delegate?.whepStreamPlayerWillEnterForeground(self)
        callbacks.willEnterForeground?()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
            guard let self else { return }
            if state == .disconnected || state == .failed {
                self.scheduleReconnect()
            }
        }
    }

    private func setupNetworkMonitoring() {
        reachability.networkStatusDidChange = { [weak self] status in
            guard let self else { return }
            self.delegate?.whepStreamPlayer(self, didChangeNetworkStatus: status)
            self.callbacks.networkStatusChanged?(status)
            self.publishMetrics()
            if status.isReachable {
                DispatchQueue.main.asyncAfter(deadline: .now() + self.configuration.networkRecoveryReconnectDelay) {
                    self.scheduleReconnect()
                }
            }
        }
    }

    private func sendWHEPOffer(_ sdp: String) {
        guard !exit, let url = URL(string: whepURL) else {
            fail(with: "WHEP URL 无效")
            return
        }
        updatePhase(.sendingOffer)
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/sdp", forHTTPHeaderField: "Content-Type")
        request.httpBody = sdp.data(using: .utf8)
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self, !self.exit else { return }
            if let error {
                self.fail(with: "发送 Offer 失败: \(error.localizedDescription)")
                return
            }
            self.delegate?.whepStreamPlayerDidSendOffer(self)
            self.callbacks.offerSent?()
            self.updatePhase(.waitingAnswer)
            if let http = response as? HTTPURLResponse, http.statusCode == 201 {
                if let location = http.allHeaderFields["Location"] as? String {
                    self.whepResourceURL = location
                    self.publishMetrics()
                    self.delegate?.whepStreamPlayer(self, didObtainResourceURL: location)
                    self.callbacks.resourceURLObtained?(location)
                }
                if let data, let sdpStr = String(data: data, encoding: .utf8) {
                    self.setRemoteAnswer(sdpStr)
                } else {
                    self.fail(with: "WHEP Answer 数据为空")
                }
            } else {
                let code = (response as? HTTPURLResponse)?.statusCode ?? -1
                self.fail(with: "WHEP 服务端响应异常，HTTP \(code)")
            }
        }.resume()
    }

    private func setRemoteAnswer(_ sdp: String) {
        updatePhase(.settingRemoteDescription)
        let answer = RTCSessionDescription(type: .answer, sdp: sdp)
        peerConnection?.setRemoteDescription(answer) { [weak self] error in
            guard let self else { return }
            if let error {
                self.fail(with: "设置远端 SDP 失败: \(error.localizedDescription)")
                return
            }
            self.delegate?.whepStreamPlayerDidReceiveAnswer(self)
            self.callbacks.answerReceived?()
            self.updatePhase(.gatheringICE)
        }
    }

    func sendIceCandidateToServer(_ candidate: RTCIceCandidate) {
        guard let resourceURL = whepResourceURL, let url = URL(string: resourceURL) else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "PATCH"
        request.setValue("application/trickle-ice-sdpfrag", forHTTPHeaderField: "Content-Type")
        request.httpBody = "a=\(candidate.sdp)".data(using: .utf8)
        URLSession.shared.dataTask(with: request).resume()
    }

    func scheduleReconnect() {
        DispatchQueue.main.async { [weak self] in
            guard let self, !self.exit, !self.isReconnecting else { return }
            if let t = self.connectionStableTime,
               Date().timeIntervalSince(t) < self.configuration.connectionStableDuration {
                return
            }
            self.show = false
            self.isReconnecting = true
            self.connectionStableTime = nil
            self.hasReceivedFirstFrame = false
            self.cleanupPeerConnection()
            self.notifyReconnecting()
            let delay = self.retryAttempts <= 1
                ? self.configuration.firstReconnectDelay
                : self.configuration.subsequentReconnectDelay
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                self.attemptReconnect()
            }
        }
    }

    private func attemptReconnect() {
        isReconnecting = false
        connectionStableTime = nil
        RTCInitializeSSL()
        factory = RTCPeerConnectionFactory.whepStreamDefaultSetup(preferredCodec: configuration.preferredVideoCodec)
        play()
    }

    func streamFailReconnection() {
        if exit || reachability.currentReachabilityStatus == .notReachable || isForeground { return }
        if retryAttempts >= configuration.maxRetryAttempts {
            changeStream()
            return
        }
        if retryAttempts > configuration.maxRetryAttempts {
            stop()
            cleanupPeerConnection()
            return
        }
        retryAttempts += 1
        scheduleReconnect()
    }

    private func changeStream() {
        DispatchQueue.main.async { [weak self] in
            guard let self, !self.exit else { return }
            self.exit = true
            self.stop()
            self.cleanupPeerConnection()
            self.delegate?.whepStreamPlayerDidReconnectFail(self)
            self.callbacks.reconnectFail?()
        }
    }

    func cleanupPeerConnection() {
        remoteVideoTrack?.remove(renderView)
        peerConnection?.delegate = nil
        peerConnection?.close()
        peerConnection = nil
        factory?.stopAecDump()
        factory = nil
        remoteVideoTrack = nil
        remoteAudioTrack = nil
        whepResourceURL = nil
        RTCCleanupSSL()
        DispatchQueue.main.async { [weak self] in
            self?.notifyStreamStopped()
        }
    }

    private func cleanup() {
        exit = true
        remoteAudioTrack?.isEnabled = false
        remoteVideoTrack?.remove(renderView)
        peerConnection?.delegate = nil
        peerConnection?.close()
        peerConnection = nil
        remoteVideoTrack = nil
        remoteAudioTrack = nil
        whepResourceURL = nil
        factory = nil
        RTCCleanupSSL()
        NotificationCenter.default.removeObserver(self)
        reachability.networkStatusDidChange = nil
    }

    func handleVideoSizeChange(_ size: CGSize) {
        currentVideoSize = size
        show = true
        retryAttempts = 0
        if connectionStableTime == nil { connectionStableTime = Date() }
        if !hasReceivedFirstFrame {
            hasReceivedFirstFrame = true
            updatePhase(.firstFrameRendered)
            delegate?.whepStreamPlayerDidRenderFirstFrame(self)
            callbacks.firstFrameRendered?()
        }
        publishMetrics()
        delegate?.whepStreamPlayer(self, didChangeVideoSize: size)
        callbacks.videoChangeSize?(size)
    }
}
