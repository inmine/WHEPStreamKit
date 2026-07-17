//
//  WHEPStreamVideoLayoutCoordinator.swift
//  WHEPStreamKit
//

import UIKit
import WebRTC

/// 视频布局协调器，根据容器尺寸、横竖屏与填充模式动态调整 RTCMTLVideoView 约束。
public final class WHEPStreamVideoLayoutCoordinator {
    public var isLandscape: Bool
    public var isStreamFill: Bool
    public weak var lastNotifiedBoundPlayer: WHEPStreamPlayer?
    public weak var webrtcView: RTCMTLVideoView?
    public weak var containerView: UIView?
    public var topConstraint: NSLayoutConstraint?
    public var bottomConstraint: NSLayoutConstraint?
    public var leadingConstraint: NSLayoutConstraint?
    public var trailingConstraint: NSLayoutConstraint?
    public var centerXConstraint: NSLayoutConstraint?
    public var centerYConstraint: NSLayoutConstraint?
    public var widthConstraint: NSLayoutConstraint?
    public var heightConstraint: NSLayoutConstraint?

    public init(isLandscape: Bool, isStreamFill: Bool) {
        self.isLandscape = isLandscape
        self.isStreamFill = isStreamFill
    }

    /// 根据视频原始尺寸更新布局约束
    public func updateVideoConstraints(
        videoSize: CGSize,
        containerSize: CGSize,
        isLandscape: Bool,
        isStreamFill: Bool
    ) {
        guard let webrtcView,
              let containerView,
              videoSize.width > 0,
              videoSize.height > 0,
              containerSize.width > 0,
              containerSize.height > 0 else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            [
                self.topConstraint,
                self.bottomConstraint,
                self.leadingConstraint,
                self.trailingConstraint,
                self.centerXConstraint,
                self.centerYConstraint,
                self.widthConstraint,
                self.heightConstraint
            ].forEach { $0?.isActive = false }
            if isStreamFill {
                self.topConstraint?.isActive = true
                self.bottomConstraint?.isActive = true
                self.leadingConstraint?.isActive = true
                self.trailingConstraint?.isActive = true
                webrtcView.videoContentMode = .scaleToFill
            } else {
                let ratio = videoSize.width / videoSize.height
                if isLandscape {
                    let h = containerSize.height
                    let w = h * ratio
                    self.heightConstraint?.constant = h
                    self.widthConstraint?.constant = w
                    self.centerXConstraint?.isActive = true
                    self.centerYConstraint?.isActive = true
                    self.heightConstraint?.isActive = true
                    self.widthConstraint?.isActive = true
                } else {
                    let w = containerSize.width
                    let h = w / ratio
                    self.widthConstraint?.constant = w
                    self.heightConstraint?.constant = h
                    self.centerXConstraint?.isActive = true
                    self.centerYConstraint?.isActive = true
                    self.widthConstraint?.isActive = true
                    self.heightConstraint?.isActive = true
                }
            }
            containerView.setNeedsLayout()
            containerView.layoutIfNeeded()
        }
    }
}
