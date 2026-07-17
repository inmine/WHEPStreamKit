//
//  WHEPStreamPlayer+PeerConnectionDelegate.swift
//  WHEPStreamKit
//

import Foundation
import WebRTC

extension WHEPStreamPlayer: RTCPeerConnectionDelegate {
    public func peerConnection(_ peerConnection: RTCPeerConnection, didGenerate candidate: RTCIceCandidate) {
        if candidate.sdp.contains("tcptype passive") { return }
        sendIceCandidateToServer(candidate)
    }

    public func peerConnection(_ peerConnection: RTCPeerConnection, didRemove candidates: [RTCIceCandidate]) {}

    public func peerConnectionShouldNegotiate(_ peerConnection: RTCPeerConnection) {}

    public func peerConnection(_ peerConnection: RTCPeerConnection, didChange stateChanged: RTCSignalingState) {
        delegate?.whepStreamPlayer(self, didChangeSignalingState: stateChanged)
        callbacks.signalingStateChanged?(stateChanged)
    }

    public func peerConnection(_ peerConnection: RTCPeerConnection, didAdd stream: RTCMediaStream) {}

    public func peerConnection(_ peerConnection: RTCPeerConnection, didRemove stream: RTCMediaStream) {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            if let videoTrack = stream.videoTracks.first {
                videoTrack.remove(self.renderView)
            }
            self.notifyStreamStopped()
        }
    }

    public func peerConnection(
        _ peerConnection: RTCPeerConnection,
        didAdd receiver: RTCRtpReceiver,
        streams: [RTCMediaStream]
    ) {
        guard let track = receiver.track else { return }
        if track.kind == "video", let videoTrack = track as? RTCVideoTrack {
            remoteVideoTrack = videoTrack
            updatePhase(.receivingVideoTrack)
            delegate?.whepStreamPlayerDidReceiveVideoTrack(self)
            callbacks.videoTrackReceived?()
            publishMetrics()
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                videoTrack.add(self.renderView)
                self.updatePhase(.connecting)
                DispatchQueue.main.asyncAfter(deadline: .now() + self.configuration.firstFramePlayingDelay) {
                    self.notifyStreamPlaying()
                }
            }
        } else if track.kind == "audio", let audioTrack = track as? RTCAudioTrack {
            remoteAudioTrack = audioTrack
            updatePhase(.receivingAudioTrack)
            audioTrack.isEnabled = !isMuted
            delegate?.whepStreamPlayerDidReceiveAudioTrack(self)
            callbacks.audioTrackReceived?()
            publishMetrics()
        }
    }

    public func peerConnection(_ peerConnection: RTCPeerConnection, didChange newState: RTCIceConnectionState) {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.delegate?.whepStreamPlayer(self, didChangeICEConnectionState: newState)
            self.callbacks.iceConnectionStateChanged?(newState)
            switch newState {
            case .connected, .completed:
                AVAudioSession.whepStreamSetSpeakerEnabled(self.configuration.speakerEnabled)
                self.connectionStableTime = Date()
                self.updatePhase(.connecting)
            case .disconnected, .failed:
                if let t = self.connectionStableTime,
                   Date().timeIntervalSince(t) < self.configuration.connectionStableDuration {
                    return
                }
                if self.show {
                    self.scheduleReconnect()
                } else {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
                        guard let self, !self.show, !self.exit else { return }
                        self.scheduleReconnect()
                    }
                }
            case .closed:
                if let t = self.connectionStableTime,
                   Date().timeIntervalSince(t) < self.configuration.connectionStableDuration {
                    return
                }
                self.scheduleReconnect()
            default:
                break
            }
        }
    }

    public func peerConnection(_ peerConnection: RTCPeerConnection, didChange newState: RTCIceGatheringState) {
        delegate?.whepStreamPlayer(self, didChangeICEGatheringState: newState)
        callbacks.iceGatheringStateChanged?(newState)
        if newState == .gathering {
            updatePhase(.gatheringICE)
        }
    }

    public func peerConnection(_ peerConnection: RTCPeerConnection, didOpen dataChannel: RTCDataChannel) {}

    public func peerConnection(_ peerConnection: RTCPeerConnection, didChange newState: RTCPeerConnectionState) {
        delegate?.whepStreamPlayer(self, didChangePeerConnectionState: newState)
        callbacks.peerConnectionStateChanged?(newState)
        switch newState {
        case .closed:
            streamFailReconnection()
        default:
            break
        }
    }

    public func peerConnection(
        _ peerConnection: RTCPeerConnection,
        didFailToGatherIceCandidate error: RTCIceCandidateErrorEvent
    ) {
        WHEPStreamLogger.warning("ICE 候选收集失败: \(error.errorText)")
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            guard let self else { return }
            if self.show { return }
            if let t = self.connectionStableTime,
               Date().timeIntervalSince(t) < self.configuration.connectionStableDuration {
                return
            }
            if !self.show, !self.exit {
                self.scheduleReconnect()
            }
        }
    }
}
