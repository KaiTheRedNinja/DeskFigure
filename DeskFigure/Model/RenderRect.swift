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

protocol RectangleRenderable: Renderable {
    /// The colour to render this obstacle as
    var renderColor: NSColor { get }
}

struct ArbitraryRect: RectangleRenderable, Obstacle {
    var frame: NSRect
    var fill: Bool = false
    var solidSides: Bool { false }
    var renderColor: NSColor

    func drawInParent() {
        renderColor.setStroke()
        renderColor.setFill()
        let rectangle = NSBezierPath(rect: frame)
        rectangle.lineWidth = 1
        rectangle.stroke()
        if fill {
            rectangle.fill()
        }

        let text = NSString(string: "\(frame)")
        let textFontAttributes = [
            NSAttributedString.Key.foregroundColor: renderColor
        ]
        text.draw(at: frame.origin, withAttributes: textFontAttributes)
    }
}

extension RectangleRenderable {
    func drawInParent() {
        renderColor.setStroke()
        let rectangle = NSBezierPath(rect: frame)
        rectangle.lineWidth = 1
        rectangle.stroke()

        let text = NSString(string: "\(frame)")
        let textFontAttributes = [
            NSAttributedString.Key.foregroundColor: renderColor
        ]
        text.draw(at: frame.origin, withAttributes: textFontAttributes)
    }
}
