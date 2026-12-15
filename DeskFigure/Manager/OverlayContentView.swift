//
//  OverlayContentView.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 9/12/26.
//

import SwiftUI

class OverlayContentView: NSView {
    var renderables: [Renderable] = []
    var overlayString: String = ""
    var drawBorder: Bool = true

    override func draw(_ dirtyRect: NSRect) {
        // draw a border rect
        if drawBorder {
            NSColor.red.setStroke()
            let rectangle = NSBezierPath(rect: self.bounds)
            rectangle.lineWidth = 5
            rectangle.stroke()

            let desc = NSString(string: overlayString + "\nPress esc to deactivate DeskFigure\n\(renderables.count) renderables")
            let descFontAttributes = [
                NSAttributedString.Key.foregroundColor: NSColor.red
            ]
            desc.draw(at: .init(x: 50, y: 50), withAttributes: descFontAttributes)
        }

        // redraw all rectangles that are inside the view's bounds
        for item in renderables where item.frame.intersects(bounds) {
            item.drawInParent()
        }
    }
}
