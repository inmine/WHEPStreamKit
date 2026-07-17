//
//  WHEPStreamVideoView.swift
//  WHEPStreamKit
//

import SwiftUI
import UIKit
import WebRTC

/// WHEP 视频 SwiftUI 视图，自动创建播放器并绑定布局协调器。
public struct WHEPStreamVideoView: UIViewRepresentable {
    public let whepURL: String
    @Binding public var player: WHEPStreamPlayer?
    public let configuration: WHEPStreamConfiguration
    public let isLandscape: Bool
    public let isStreamFill: Bool
    public let onVideoSizeChanged: ((CGSize) -> Void)?
    public let onPlayerInstanceBound: ((WHEPStreamPlayer?) -> Void)?
    public let onLoadingPhaseChanged: ((WHEPStreamLoadingPhase) -> Void)?
    public let onMetricsUpdated: ((WHEPStreamPlayerMetrics) -> Void)?

    public init(
        whepURL: String,
        player: Binding<WHEPStreamPlayer?>,
        configuration: WHEPStreamConfiguration = .default,
        isLandscape: Bool,
        isStreamFill: Bool,
        onVideoSizeChanged: ((CGSize) -> Void)? = nil,
        onPlayerInstanceBound: ((WHEPStreamPlayer?) -> Void)? = nil,
        onLoadingPhaseChanged: ((WHEPStreamLoadingPhase) -> Void)? = nil,
        onMetricsUpdated: ((WHEPStreamPlayerMetrics) -> Void)? = nil
    ) {
        self.whepURL = whepURL
        _player = player
        self.configuration = configuration
        self.isLandscape = isLandscape
        self.isStreamFill = isStreamFill
        self.onVideoSizeChanged = onVideoSizeChanged
        self.onPlayerInstanceBound = onPlayerInstanceBound
        self.onLoadingPhaseChanged = onLoadingPhaseChanged
        self.onMetricsUpdated = onMetricsUpdated
    }

    public func makeCoordinator() -> Coordinator {
        Coordinator(isLandscape: isLandscape, isStreamFill: isStreamFill)
    }

    public func makeUIView(context: Context) -> UIView {
        let containerView = UIView()
        containerView.backgroundColor = .black

        let webrtcView = RTCMTLVideoView()
        webrtcView.videoContentMode = .scaleToFill
        webrtcView.backgroundColor = .clear
        webrtcView.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(webrtcView)

        context.coordinator.layoutCoordinator.webrtcView = webrtcView
        context.coordinator.layoutCoordinator.containerView = containerView

        let top = webrtcView.topAnchor.constraint(equalTo: containerView.topAnchor)
        let bottom = webrtcView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
        let leading = webrtcView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor)
        let trailing = webrtcView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor)
        let centerX = webrtcView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor)
        let centerY = webrtcView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor)
        let width = webrtcView.widthAnchor.constraint(equalToConstant: 0)
        let height = webrtcView.heightAnchor.constraint(equalToConstant: 0)

        let layout = context.coordinator.layoutCoordinator
        layout.topConstraint = top
        layout.bottomConstraint = bottom
        layout.leadingConstraint = leading
        layout.trailingConstraint = trailing
        layout.centerXConstraint = centerX
        layout.centerYConstraint = centerY
        layout.widthConstraint = width
        layout.heightConstraint = height
        NSLayoutConstraint.activate([top, bottom, leading, trailing])

        if let existing = player, existing.whepURL != whepURL {
            existing.setMuted(true)
            existing.stop()
            player = nil
        }

        let streamPlayer = WHEPStreamPlayer(
            renderView: webrtcView,
            whepURL: whepURL,
            configuration: configuration
        )
        streamPlayer.containerView = containerView
        bindPlayerCallbacks(streamPlayer, coordinator: context.coordinator)
        DispatchQueue.main.async {
            player = streamPlayer
            notifyPlayerBoundIfNeeded(streamPlayer, coordinator: context.coordinator)
        }
        return containerView
    }

    public func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.layoutCoordinator.isLandscape = isLandscape
        context.coordinator.layoutCoordinator.isStreamFill = isStreamFill
        if let webrtcView = context.coordinator.layoutCoordinator.webrtcView {
            webrtcView.videoContentMode = .scaleToFill
        }
        if let currentPlayer = player, currentPlayer.whepURL != whepURL {
            currentPlayer.setMuted(true)
            currentPlayer.stop()
            player = nil
        }
        if let currentPlayer = player {
            currentPlayer.containerView = uiView
            bindPlayerCallbacks(currentPlayer, coordinator: context.coordinator)
            notifyPlayerBoundIfNeeded(currentPlayer, coordinator: context.coordinator)
        } else {
            notifyPlayerBoundIfNeeded(nil, coordinator: context.coordinator)
        }
    }

    public static func dismantleUIView(_ uiView: UIView, coordinator: Coordinator) {}

    private func bindPlayerCallbacks(_ streamPlayer: WHEPStreamPlayer, coordinator: Coordinator) {
        let layout = coordinator.layoutCoordinator
        streamPlayer.videoChangeSizeCallback = { [weak layout] size in
            guard let layout, let container = layout.containerView else { return }
            layout.updateVideoConstraints(
                videoSize: size,
                containerSize: container.bounds.size,
                isLandscape: isLandscape,
                isStreamFill: isStreamFill
            )
            onVideoSizeChanged?(size)
        }
        streamPlayer.loadingPhaseDidChangeCallback = onLoadingPhaseChanged
        streamPlayer.metricsDidUpdateCallback = onMetricsUpdated
    }

    private func notifyPlayerBoundIfNeeded(_ newPlayer: WHEPStreamPlayer?, coordinator: Coordinator) {
        guard let callback = onPlayerInstanceBound else { return }
        if coordinator.layoutCoordinator.lastNotifiedBoundPlayer === newPlayer { return }
        coordinator.layoutCoordinator.lastNotifiedBoundPlayer = newPlayer
        DispatchQueue.main.async {
            callback(newPlayer)
        }
    }

    public class Coordinator {
        let layoutCoordinator: WHEPStreamVideoLayoutCoordinator

        init(isLandscape: Bool, isStreamFill: Bool) {
            layoutCoordinator = WHEPStreamVideoLayoutCoordinator(
                isLandscape: isLandscape,
                isStreamFill: isStreamFill
            )
        }
    }
}
