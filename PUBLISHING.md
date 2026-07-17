# WHEPStreamKit 发布指南

## 1. 初始化 Git 仓库

```bash
cd WHEPStreamKit
git init
git add .
git commit -m "feat: initial release 1.0.0"
git branch -M main
git remote add origin https://github.com/inmine/WHEPStreamKit.git
git push -u origin main
git tag 1.0.0
git push origin 1.0.0
```

> WebRTC.xcframework 体积较大（约 500MB），首次 push 可能较慢。建议使用 Git LFS 或独立 Release 附件（可选）。

## 2. CocoaPods Trunk

```bash
pod lib lint WHEPStreamKit.podspec --allow-warnings
pod trunk push WHEPStreamKit.podspec --allow-warnings
```

Pod 未收录前，消费者可使用 Git 源：

```ruby
pod 'WHEPStreamKit', :git => 'https://github.com/inmine/WHEPStreamKit.git', :tag => '1.0.0'
```

## 3. Swift Package Manager

Tag `1.0.0` 推送后，SPM 可通过 Git URL 直接引用：

```
https://github.com/inmine/WHEPStreamKit.git
```

## 4. Subspec 说明

| Subspec | 用途 |
|---------|------|
| `WHEPStreamKit`（默认 Swift） | Swift + SwiftUI |
| `WHEPStreamKit/Core` | 仅播放器核心 |
| `WHEPStreamKit/ObjectiveC` | ObjC 桥接 API |

## 5. 版本升级

1. 修改 `WHEPStreamKit.podspec` 与 `Package.swift` 版本号
2. 更新 `README.md` 版本说明
3. 提交并打 Tag
4. `pod trunk push`（如已发布到 Trunk）
