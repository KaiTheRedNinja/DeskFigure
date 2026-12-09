//
//  OverlayContentView.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 9/12/26.
//

import SwiftUI

class OverlayContentView: NSView {
    var rects: [RenderRect] = []

    override func draw(_ dirtyRect: NSRect) {
        // draw a border rect
        NSColor.red.setStroke()
        let rectangle = NSBezierPath(rect: self.bounds)
        rectangle.lineWidth = 5
        rectangle.stroke()

        // redraw all rectangles that intersect the dirty rect, and that are inside the view's bounds
        for rect in rects where rect.rect.intersects(dirtyRect) && rect.rect.intersects(bounds) {
            rect.color.setStroke()
            let rectangle = NSBezierPath(rect: rect.rect)
            rectangle.lineWidth = 1
            rectangle.stroke()

            let text = NSString(string: "\(rect)")
            let textFontAttributes = [
                NSAttributedString.Key.foregroundColor: rect.color
            ]
            text.draw(at: rect.rect.origin, withAttributes: textFontAttributes)
        }
    }
}
