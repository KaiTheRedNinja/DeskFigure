//
//  RenderRect.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 9/12/26.
//

import AppKit

protocol Renderable {
    /// The frame of the item in the parent's coordinate system.
    var frame: NSRect { get set }

    /// Draws the given view in the parent's coordinate system.
    func drawInParent()

    /// Offsets the given view by an offset
    func offsettingPosition(by offset: CGSize) -> Self
}

extension Renderable {
    func offsettingPosition(by offset: CGSize) -> Self {
        var copy = self
        copy.frame = .init(
            x: self.frame.minX + offset.width,
            y: self.frame.minY + offset.height,
            width: self.frame.width,
            height: self.frame.height
        )
        return copy
    }
}

struct ArbitraryRect: Renderable {
    var frame: NSRect
    var lineWidth: CGFloat = 1
    var showFrameText: Bool = true
    var fillColor: NSColor?
    var renderColor: NSColor

    var solidSides: Bool { false }
    var hitboxColor: NSColor { renderColor }
    var hasAdditionalUI: Bool { false }

    init(frame: NSRect, lineWidth: CGFloat = 1, showFrameText: Bool = true, fillColor: NSColor? = nil, renderColor: NSColor) {
        self.frame = frame
        self.lineWidth = lineWidth
        self.showFrameText = showFrameText
        self.fillColor = fillColor
        self.renderColor = renderColor
    }

    func drawInParent() {
        renderColor.setStroke()
        let rectangle = NSBezierPath(rect: frame)
        rectangle.lineWidth = lineWidth
        rectangle.stroke()
        if let fillColor {
            fillColor.setFill()
            rectangle.fill()
        }

        if showFrameText {
            let text = NSString(string: "\(frame)")
            let textFontAttributes = [
                NSAttributedString.Key.foregroundColor: renderColor
            ]
            text.draw(at: frame.origin, withAttributes: textFontAttributes)
        }
    }
}
