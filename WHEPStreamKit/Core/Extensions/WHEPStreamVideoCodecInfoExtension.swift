//
//  WHEPStreamVideoCodecInfoExtension.swift
//  WHEPStreamKit
//

import WebRTC

extension RTCVideoCodecInfo {
    /// WHEP 流推荐 H.264 编解码参数
    public static func whepStreamH264Codec() -> RTCVideoCodecInfo {
        var params: [String: String] = [:]
        params["level-asymmetry-allowed"] = "1"
        params["packetization-mode"] = "1"
        params["profile-level-id"] = "42e01f"
        params["max-fr"] = "30"
        params["x-google-start-bitrate"] = "300"
        params["x-google-max-bitrate"] = "1500"
        params["x-google-min-bitrate"] = "150"
        params["x-google-disable-b-frames"] = "1"
        params["x-google-max-quantization"] = "42"
        return RTCVideoCodecInfo(name: kRTCVideoCodecH264Name, parameters: params)
    }
}
