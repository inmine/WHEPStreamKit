# WHEPStreamKit

**当前版本：1.0.2**

iOS WHEP 协议 WebRTC 直播拉流组件库，内置 WebRTC.xcframework，支持 Swift / Objective-C / CocoaPods / SPM。

- 仓库地址：[https://github.com/inmine/WHEPStreamKit](https://github.com/inmine/WHEPStreamKit)
- SPM / Git 地址：`https://github.com/inmine/WHEPStreamKit.git`

---

## 特性

- 完整 WHEP 流程：Offer → Answer → ICE Trickle
- 丰富生命周期回调：加载阶段、进度、ICE/信令状态、重连、指标快照
- SwiftUI `WHEPStreamVideoView` + UIKit `WHEPStreamPlayer`
- Objective-C 桥接子模块 `WHEPStreamKit/ObjectiveC`
- 自动重连、网络恢复、前后台码率调整
- 内置截图、静音、扬声器控制

## 系统要求

- iOS 16.0+
- Swift 5.9+
- Xcode 15+

## 安装

### Swift 项目（默认）

```ruby
pod 'WHEPStreamKit'
```

包含 Core + SwiftUI 视图。

### Objective-C 项目

```ruby
pod 'WHEPStreamKit/ObjectiveC'
```

包含 Core + ObjC 桥接 API（`WHEPStreamPlayerBridge`）。

### 仅 Core（自行封装 UI）

```ruby
pod 'WHEPStreamKit/Core'
```

### Swift Package Manager

```swift
dependencies: [
    .package(url: "https://github.com/inmine/WHEPStreamKit.git", exact: "1.0.2")
]
```

### 本地联调

```ruby
pod 'WHEPStreamKit', :path => 'WHEPStreamKit'
```

## Swift 快速开始

```swift
import WHEPStreamKit
import WebRTC

let renderView = RTCMTLVideoView()
let player = WHEPStreamPlayer(renderView: renderView, whepURL: "https://example.com/whep/stream")

player.loadingPhaseDidChangeCallback = { phase in
    print(phase.localizedDescription, phase.estimatedProgress)
}

player.streamPlayingCallback = {
    print("播放中")
}

player.play()
```

### SwiftUI

```swift
WHEPStreamVideoView(
    whepURL: whepURL,
    player: $player,
    isLandscape: false,
    isStreamFill: true,
    onLoadingPhaseChanged: { phase in
        print(phase.localizedDescription)
    },
    onPlayerInstanceBound: { player in
        player?.play()
    }
)
```

## Objective-C 快速开始

```objc
@import WHEPStreamKit;
#import <WebRTC/WebRTC.h>

RTCMTLVideoView *view = [[RTCMTLVideoView alloc] init];
WHEPStreamPlayerBridge *player =
    [[WHEPStreamPlayerBridge alloc] initWithRenderView:view whepURL:@"https://example.com/whep/stream"];
player.delegate = self;
[player play];
```

> Objective-C 项目使用 `pod 'WHEPStreamKit/ObjectiveC'`，并通过 `@import WHEPStreamKit` 引入 `WHEPStreamPlayerBridge` 与 `WHEPStreamPlayerDelegateObjC`。

## 主要回调

| 回调 | 说明 |
|------|------|
| `loadingPhaseDidChange` | 加载阶段变化（含进度估算） |
| `metricsDidUpdate` | 运行时指标快照 |
| `streamPlaying` | 稳定播放开始 |
| `firstFrameRendered` | 首帧渲染完成 |
| `videoChangeSize` | 视频尺寸变化 |
| `reconnecting` / `reconnectFail` | 重连中 / 重连失败 |
| `iceConnectionStateChanged` | ICE 连接状态 |
| `offerSent` / `answerReceived` | WHEP 信令里程碑 |
| `networkStatusChanged` | 网络状态变化 |

完整 API 见 `WHEPStreamPlayerDelegate` 与 `WHEPStreamPlayerCallbacks`。

## 发布

详见 [PUBLISHING.md](PUBLISHING.md)。

## License

MIT
