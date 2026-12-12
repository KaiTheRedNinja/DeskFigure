//
//  Player.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 9/12/26.
//

import SwiftUI

struct Player: Hashable, Renderable {
    var frame: NSRect
    var velocity: NSSize
    var isGrounded: Bool = true
    var isClimbing: Bool = false
    var pose: StickmanPose

    var searchRegion: NSRect {
        let lhsSearch = frame.width * (velocity.width < 0 ? 5 : 1)
        let rhsSearch = frame.width * (velocity.width > 0 ? 5 : 1)
        let topSearch = frame.height * (velocity.height > 0 ? 5 : 1)
        let btmSearch = frame.height * (velocity.height != 0 ? 5 : 1)

        return NSRect(center: frame.center, xNeg: lhsSearch, xPos: rhsSearch, yNeg: btmSearch, yPos: topSearch)
    }

    static let zero = Player(frame: .zero, velocity: .zero, pose: .zero)
}

extension Player {
    func drawInParent() {
        // bounds
        NSColor.blue.setStroke()
        let rectangle = NSBezierPath(rect: frame)
        rectangle.lineWidth = 1
        rectangle.stroke()
    }
}
