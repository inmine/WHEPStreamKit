//
//  WHEPStreamAVAudioSessionExtension.swift
//  WHEPStreamKit
//

import AVFoundation

extension AVAudioSession {
    /// 配置扬声器或听筒输出，用于 WebRTC 音频播放。
    static func whepStreamSetSpeakerEnabled(_ speakerOn: Bool) {
        let session = AVAudioSession.sharedInstance()
        do {
            if speakerOn {
                try session.setCategory(.playback, mode: .default, options: .allowBluetoothHFP)
                try session.overrideOutputAudioPort(.speaker)
            } else {
                try session.setCategory(.playAndRecord, mode: .default, options: .allowBluetoothHFP)
                try session.overrideOutputAudioPort(.none)
            }
            try session.setActive(true)
        } catch {
            WHEPStreamLogger.debug("AVAudioSession 配置失败: \(error.localizedDescription)")
        }
    }
}
