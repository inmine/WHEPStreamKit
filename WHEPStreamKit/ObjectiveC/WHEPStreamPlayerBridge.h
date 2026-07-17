//
//  WHEPStreamPlayerBridge.h
//  WHEPStreamKit
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "WHEPStreamPlayerDelegateObjC.h"

NS_ASSUME_NONNULL_BEGIN

@class RTCMTLVideoView;

/// Objective-C 可用的 WHEP 播放器桥接类（Swift 实现，ObjC 名称为 WHEPStreamPlayerBridge）
@interface WHEPStreamPlayerBridge : NSObject

@property (nonatomic, weak, nullable) id<WHEPStreamPlayerDelegateObjC> delegate;
@property (nonatomic, readonly) RTCMTLVideoView *renderView;
@property (nonatomic, readonly, copy) NSString *whepURL;
@property (nonatomic, weak, nullable) UIView *containerView;
@property (nonatomic, assign, getter=isMuted) BOOL muted;
@property (nonatomic, readonly) WHEPStreamLoadingPhaseObjC loadingPhase;
@property (nonatomic, readonly) double loadingProgress;
@property (nonatomic, readonly) BOOL isPlaying;
@property (nonatomic, readonly) BOOL isReconnecting;
@property (nonatomic, readonly) NSInteger retryAttempt;
@property (nonatomic, readonly, nullable, copy) NSString *whepResourceURL;

- (instancetype)initWithRenderView:(RTCMTLVideoView *)renderView whepURL:(NSString *)whepURL;
- (void)play;
- (void)stop;
- (void)setMuted:(BOOL)muted;
- (nullable UIImage *)captureSnapshot;

@end

NS_ASSUME_NONNULL_END
