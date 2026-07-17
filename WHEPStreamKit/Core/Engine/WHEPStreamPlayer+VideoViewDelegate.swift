//
//  WHEPStreamPlayer+VideoViewDelegate.swift
//  WHEPStreamKit
//

import CoreGraphics
import WebRTC

extension WHEPStreamPlayer: RTCVideoViewDelegate {
    public func videoView(_ videoView: RTCVideoRenderer, didChangeVideoSize size: CGSize) {
        WHEPStreamLogger.info("视频尺寸: \(size)")
        DispatchQueue.main.async { [weak self] in
            self?.handleVideoSizeChange(size)
        }
    }
}
