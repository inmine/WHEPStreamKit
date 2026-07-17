//
//  WHEPStreamPlayerDelegateObjC.h
//  WHEPStreamKit
//

#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import "WHEPStreamLoadingPhaseObjC.h"

@class WHEPStreamPlayerBridge;

NS_ASSUME_NONNULL_BEGIN

/// Objective-C 播放器代理协议
@protocol WHEPStreamPlayerDelegateObjC <NSObject>
@optional
- (void)whepStreamPlayerBridge:(WHEPStreamPlayerBridge *)bridge didChangeLoadingPhase:(WHEPStreamLoadingPhaseObjC)phase;
- (void)whepStreamPlayerBridge:(WHEPStreamPlayerBridge *)bridge didUpdateLoadingProgress:(double)progress;
- (void)whepStreamPlayerBridgeDidStartPlaying:(WHEPStreamPlayerBridge *)bridge;
- (void)whepStreamPlayerBridgeDidStop:(WHEPStreamPlayerBridge *)bridge;
- (void)whepStreamPlayerBridge:(WHEPStreamPlayerBridge *)bridge didChangeVideoSize:(CGSize)size;
- (void)whepStreamPlayerBridgeDidRenderFirstFrame:(WHEPStreamPlayerBridge *)bridge;
- (void)whepStreamPlayerBridgeDidReceiveVideoTrack:(WHEPStreamPlayerBridge *)bridge;
- (void)whepStreamPlayerBridgeDidReceiveAudioTrack:(WHEPStreamPlayerBridge *)bridge;
- (void)whepStreamPlayerBridge:(WHEPStreamPlayerBridge *)bridge isReconnectingAttempt:(NSInteger)attempt maxAttempts:(NSInteger)maxAttempts;
- (void)whepStreamPlayerBridgeDidReconnectFail:(WHEPStreamPlayerBridge *)bridge;
- (void)whepStreamPlayerBridgeDidSendOffer:(WHEPStreamPlayerBridge *)bridge;
- (void)whepStreamPlayerBridgeDidReceiveAnswer:(WHEPStreamPlayerBridge *)bridge;
- (void)whepStreamPlayerBridge:(WHEPStreamPlayerBridge *)bridge didObtainResourceURL:(NSString *)url;
- (void)whepStreamPlayerBridge:(WHEPStreamPlayerBridge *)bridge didChangeNetworkStatus:(WHEPStreamNetworkStatusObjC)status;
- (void)whepStreamPlayerBridge:(WHEPStreamPlayerBridge *)bridge didChangeMuted:(BOOL)muted;
- (void)whepStreamPlayerBridgeDidEnterBackground:(WHEPStreamPlayerBridge *)bridge;
- (void)whepStreamPlayerBridgeWillEnterForeground:(WHEPStreamPlayerBridge *)bridge;
- (void)whepStreamPlayerBridge:(WHEPStreamPlayerBridge *)bridge didFailWithReason:(NSString *)reason;
@end

NS_ASSUME_NONNULL_END
