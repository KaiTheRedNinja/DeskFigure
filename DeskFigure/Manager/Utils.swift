//
//  Utils.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 9/12/26.
//

import SwiftUI

extension NSScreen {
    // accessibility corners are measured from the top-left corner of the main screen, right-down positive
    // but the mouse (and the screen) measures from the bottom-left corner of the main screen, right-up positive

    /// Converts screen coordinates to accessibility coordinates, and vice versa (the same function should do both ways)
    static func screenToAccessibility(rect: NSRect) -> NSRect {
        let mainDisplayId = CGMainDisplayID()
        guard let main = NSScreen.screens.first(where: { $0.cgDirectDisplayID == mainDisplayId }) else { return rect }
        // subtract screen height to center it at the bottom of the page
        return .init(center: .init(x: rect.midX, y: main.frame.height - rect.midY), size: rect.size)
    }
}

extension NSEvent.ModifierFlags: @retroactive Hashable {}

extension NSRect {
    var center: CGPoint {
        .init(x: midX, y: midY)
    }

    var area: CGFloat {
        width * height
    }

    init(center: CGPoint, size: CGSize) {
        self.init(origin: .init(x: center.x - size.width/2, y: center.y - size.height/2), size: size)
    }

    init(minX: CGFloat, minY: CGFloat, maxX: CGFloat, maxY: CGFloat) {
        self.init(x: minX, y: minY, width: maxX-minX, height: maxY-minY)
    }

    init(center: CGPoint, xNeg: CGFloat, xPos: CGFloat, yNeg: CGFloat, yPos: CGFloat) {
        self.init(x: center.x - xNeg, y: center.y - yNeg, width: xNeg + xPos, height: yNeg + yPos)
    }

    /// Returns the result of subtracting a tool from another
    ///
    /// - tool: The NSRect to remove
    /// - ignoreIfToolEnclosed: If this is set to true, it returns `self` if `tool` is contained by `self`
    func subtracting(tool: NSRect, ignoreIfToolEnclosed: Bool = false) -> [NSRect] {
        if ignoreIfToolEnclosed, self.contains(tool) { return [self] } // if tool is completely occluded and we are meant to ignore it
        if tool.contains(self) { return [] }        // if self is completely occluded, no part is left
        if !tool.intersects(self) { return [self] } // if self does not intersect the tool at all, all of it is preserved

        // taking coordinates as down-right positive,

        var parts: [NSRect] = []
        if self.minX < tool.minX {
            // the LHS of self is visible, form a rect
            parts.append(.init(x: self.minX, y: self.minY, width: tool.minX - self.minX, height: self.height))
        }
        if tool.maxX < self.maxX {
            // the RHS of self is visible, form a rect
            parts.append(.init(x: tool.maxX, y: self.minY, width: self.maxX - tool.maxX, height: self.height))
        }
        if self.minY < tool.minY {
            // the top of self is visible, form a rect but excluding the left/right that pokes out of tool
            parts.append(
                .init(
                    minX: max(self.minX, tool.minX),
                    minY: self.minY,
                    maxX: min(self.maxX, tool.maxX),
                    maxY: tool.minY
                )
            )
        }
        if tool.maxY < self.maxY {
            // the bottom of the shelf is visible, form a rect but excluding the left/right that pokes out of tool
            parts.append(
                .init(
                    minX: max(self.minX, tool.minX),
                    minY: tool.maxY,
                    maxX: min(self.maxX, tool.maxX),
                    maxY: tool.maxY
                )
            )
        }
        return parts
    }

    /// Crops a rect using a tool. Returns `nil` if the resulting crop results in a null rectangle.
    func masking(using tool: NSRect) -> NSRect? {
        let intersection = self.intersection(tool)
        if intersection == NSRect.null {
            return nil
        } else {
            return intersection
        }
    }
}

extension NSSize {
    func scaled(by scale: CGFloat) -> NSSize {
        .init(width: self.width * scale, height: self.height * scale)
    }
}

func clip<C: Comparable>(min minValue: C, _ value: C, max maxValue: C) -> C {
    max(minValue, min(value, maxValue))
}
