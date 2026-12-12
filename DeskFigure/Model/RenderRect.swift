//
//  RenderRect.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 9/12/26.
//

import AppKit
import Element

protocol Renderable {
    /// The frame of the item in the parent's coordinate system.
    var frame: NSRect { get set }

    /// Draws the given view in the parent's coordinate system.
    func drawInParent()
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

struct ArbitraryRect: RectangleRenderable {
    var frame: NSRect
    var renderColor: NSColor
}

protocol Obstacle: RectangleRenderable {
    /// The frame for the obstacle
    var frame: NSRect { get set }
    /// Whether or not the sides of this obstacle are solid
    var solidSides: Bool { get }
    /// The colour to render this obstacle as
    var renderColor: NSColor { get }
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

struct ScreenObstacle: Obstacle {
    var frame: NSRect
    var solidSides: Bool { true }
    var renderColor: NSColor { .cyan.withAlphaComponent(0.2) }
}

struct ElementObstacle: Obstacle {
    var frame: NSRect
    var element: Element

    var solidSides: Bool { false }
    var renderColor: NSColor { .green.withAlphaComponent(0.2) }

    /// Returns the result of subtracting a tool from another
    ///
    /// - tool: The NSRect to remove
    /// - ignoreIfToolEnclosed: If this is set to true, it returns `self` if `tool` is contained by `self`
    func subtracting(tool: NSRect, ignoreIfToolEnclosed: Bool = false) -> [ElementObstacle] {
        if ignoreIfToolEnclosed, frame.contains(tool) { return [self] } // if tool is completely occluded and we are meant to ignore it
        if tool.contains(frame) { return [] }        // if self is completely occluded, no part is left
        if !tool.intersects(frame) { return [self] } // if self does not intersect the tool at all, all of it is preserved

        // taking coordinates as down-right positive,

        var parts: [NSRect] = []
        if frame.minX < tool.minX {
            // the LHS of frame is visible, form a rect
            parts.append(.init(x: frame.minX, y: frame.minY, width: tool.minX - frame.minX, height: frame.height))
        }
        if tool.maxX < frame.maxX {
            // the RHS of frame is visible, form a rect
            parts.append(.init(x: tool.maxX, y: frame.minY, width: frame.maxX - tool.maxX, height: frame.height))
        }
        if frame.minY < tool.minY {
            // the top of frame is visible, form a rect but excluding the left/right that pokes out of tool
            parts.append(
                .init(
                    minX: max(frame.minX, tool.minX),
                    minY: frame.minY,
                    maxX: min(frame.maxX, tool.maxX),
                    maxY: tool.minY
                )
            )
        }
        if tool.maxY < frame.maxY {
            // the bottom of the shelf is visible, form a rect but excluding the left/right that pokes out of tool
            parts.append(
                .init(
                    minX: max(frame.minX, tool.minX),
                    minY: tool.maxY,
                    maxX: min(frame.maxX, tool.maxX),
                    maxY: tool.maxY
                )
            )
        }
        return parts.map { .init(frame: $0, element: self.element) }
    }

    /// Crops a rect using a tool. Returns `nil` if the resulting crop results in a null rectangle.
    func masking(using tool: NSRect) -> ElementObstacle? {
        let intersection = frame.intersection(tool)
        if intersection == NSRect.null {
            return nil
        } else {
            return .init(frame: intersection, element: element)
        }
    }
}
