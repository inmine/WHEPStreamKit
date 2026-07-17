//
//  WHEPStreamLoadingPhaseObjC.h
//  WHEPStreamKit
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Objective-C 可用的 WHEP 加载阶段枚举
typedef NS_ENUM(NSInteger, WHEPStreamLoadingPhaseObjC) {
    WHEPStreamLoadingPhaseObjCIdle = 0,
    WHEPStreamLoadingPhaseObjCInitializing,
    WHEPStreamLoadingPhaseObjCCreatingPeerConnection,
    WHEPStreamLoadingPhaseObjCCreatingOffer,
    WHEPStreamLoadingPhaseObjCSettingLocalDescription,
    WHEPStreamLoadingPhaseObjCSendingOffer,
    WHEPStreamLoadingPhaseObjCWaitingAnswer,
    WHEPStreamLoadingPhaseObjCSettingRemoteDescription,
    WHEPStreamLoadingPhaseObjCGatheringICE,
    WHEPStreamLoadingPhaseObjCConnecting,
    WHEPStreamLoadingPhaseObjCReceivingVideoTrack,
    WHEPStreamLoadingPhaseObjCReceivingAudioTrack,
    WHEPStreamLoadingPhaseObjCFirstFrameRendered,
    WHEPStreamLoadingPhaseObjCPlaying,
    WHEPStreamLoadingPhaseObjCReconnecting,
    WHEPStreamLoadingPhaseObjCStopped,
    WHEPStreamLoadingPhaseObjCFailed
};

/// Objective-C 可用的网络状态
typedef NS_ENUM(NSInteger, WHEPStreamNetworkStatusObjC) {
    WHEPStreamNetworkStatusObjCNotReachable = 0,
    WHEPStreamNetworkStatusObjCWiFi,
    WHEPStreamNetworkStatusObjCWWAN
};

NS_ASSUME_NONNULL_END
