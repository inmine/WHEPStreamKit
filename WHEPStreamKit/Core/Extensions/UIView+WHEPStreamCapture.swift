//
//  UIView+WHEPStreamCapture.swift
//  WHEPStreamKit
//

import UIKit

extension UIView {
    /// 截取当前视图层级为 UIImage，用于流快照
    func whepStreamCaptureScreenshot() -> UIImage? {
        let w = bounds.size.width
        let h = bounds.size.height
        guard w > 0, h > 0 else { return nil }
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: w, height: h))
        return renderer.image { _ in
            drawHierarchy(in: CGRect(x: 0, y: 0, width: w, height: h), afterScreenUpdates: true)
        }
    }
}
