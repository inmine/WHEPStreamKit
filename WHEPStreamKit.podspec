Pod::Spec.new do |s|
  s.name             = 'WHEPStreamKit'
  s.version          = '1.0.0'
  s.summary          = 'WHEP WebRTC live streaming player for iOS with Swift and Objective-C APIs.'
  s.description      = <<-DESC
    WHEPStreamKit wraps WebRTC.xcframework to provide a production-ready WHEP pull-stream player.
    It includes rich lifecycle callbacks (loading phases, ICE states, reconnect, metrics),
    SwiftUI/UIKit components, and an Objective-C bridge subspec for legacy projects.
    (WHEPStreamKit 封装 WebRTC.xcframework，提供可用于生产的 WHEP 拉流播放器，包含完整生命周期回调、SwiftUI/UIKit 组件，以及供 Objective-C 项目使用的桥接子模块。)
  DESC
  s.homepage         = 'https://github.com/inmine/WHEPStreamKit'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'inmine' => '287916135.com' }
  s.source           = { :git => 'https://github.com/inmine/WHEPStreamKit.git', :tag => s.version.to_s }
  s.platform         = :ios, '16.0'
  s.swift_version    = '5.9'
  s.default_subspec  = 'Swift'

  s.subspec 'Core' do |core|
    core.vendored_frameworks = 'Frameworks/WebRTC.xcframework'
    core.source_files        = 'WHEPStreamKit/WHEPStreamKit.h', 'WHEPStreamKit/Core/**/*.swift'
    core.public_header_files = 'WHEPStreamKit/WHEPStreamKit.h'
    core.frameworks            = 'Foundation', 'UIKit', 'AVFoundation', 'Network'
    core.weak_frameworks       = 'MetalKit'
  end

  s.subspec 'Swift' do |swift|
    swift.dependency 'WHEPStreamKit/Core'
    swift.source_files = 'WHEPStreamKit/Swift/**/*.swift'
    swift.frameworks     = 'SwiftUI'
  end

  s.subspec 'ObjectiveC' do |oc|
    oc.dependency 'WHEPStreamKit/Core'
    oc.source_files         = 'WHEPStreamKit/ObjectiveC/**/*.{h,swift}'
    oc.public_header_files   = 'WHEPStreamKit/ObjectiveC/**/*.h'
  end
end
