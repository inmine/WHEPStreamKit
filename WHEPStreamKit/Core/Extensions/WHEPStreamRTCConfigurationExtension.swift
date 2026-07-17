//
//  WHEPStreamRTCConfigurationExtension.swift
//  WHEPStreamKit
//

import WebRTC

extension RTCConfiguration {
    /// 根据 WHEPStreamConfiguration 构建 RTCConfiguration
    static func whepStreamConfiguration(from config: WHEPStreamConfiguration) -> RTCConfiguration {
        let rtcConfig = RTCConfiguration()
        rtcConfig.iceServers = config.iceServerURLs.map { RTCIceServer(urlStrings: [$0]) }
        rtcConfig.enableDscp = true
        rtcConfig.sdpSemantics = .unifiedPlan
        rtcConfig.bundlePolicy = .maxBundle
        rtcConfig.continualGatheringPolicy = .gatherContinually
        rtcConfig.iceTransportPolicy = .all
        rtcConfig.tcpCandidatePolicy = .enabled
        return rtcConfig
    }
}
