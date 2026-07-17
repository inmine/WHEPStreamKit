//
//  WHEPStreamPeerConnectionFactoryExtension.swift
//  WHEPStreamKit
//

import WebRTC

extension RTCPeerConnectionFactory {
    /// 使用指定编解码器创建 PeerConnectionFactory
    static func whepStreamDefaultSetup(preferredCodec: RTCVideoCodecInfo?) -> RTCPeerConnectionFactory {
        let encoder = RTCDefaultVideoEncoderFactory()
        if let codec = preferredCodec {
            encoder.preferredCodec = codec
        }
        let decoder = RTCDefaultVideoDecoderFactory()
        return RTCPeerConnectionFactory(encoderFactory: encoder, decoderFactory: decoder)
    }
}
