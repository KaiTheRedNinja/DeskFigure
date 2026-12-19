//
//  Player.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 9/12/26.
//

import SwiftUI

struct Player: Hashable, @MainActor Renderable, Obstacle {
    var frame: NSRect
    var velocity: NSSize
    var isGrounded: Bool = true
    var isClimbing: Bool = false
    var isGrabbed: Bool = false
    var pose: StickmanPose
    var color: NSColor = .red

    var solidSides: Bool { false }
    var renderColor: NSColor { .clear }

    init(
        frame: NSRect,
        velocity: NSSize,
        isGrounded: Bool = false,
        isClimbing: Bool = false,
        isGrabbed: Bool = false,
        pose: StickmanPose,
        color: NSColor
    ) {
        self.frame = frame
        self.velocity = velocity
        self.isGrounded = isGrounded
        self.isClimbing = isClimbing
        self.isGrabbed = isGrabbed
        self.pose = pose
        self.color = color
    }

    var searchRegion: NSRect {
        let lhsSearch = frame.width * (velocity.width < 0 ? 5 : 1)
        let rhsSearch = frame.width * (velocity.width > 0 ? 5 : 1)
        let topSearch = frame.height * (velocity.height > 0 ? 5 : 1)
        let btmSearch = frame.height * (velocity.height != 0 ? 5 : 1)

        return NSRect(center: frame.center, xNeg: lhsSearch, xPos: rhsSearch, yNeg: btmSearch, yPos: topSearch)
    }

    static let zero = Player(frame: .zero, velocity: .zero, pose: .zero, color: .purple)

    func offsettingPosition(by offset: CGSize) -> Player {
        let offsetVec = NSPoint(x: offset.width, y: offset.height)
        let newFrame = NSRect(origin: frame.origin + offsetVec, size: frame.size)
        let newPose = StickmanPose(
            headCenter: pose.headCenter + offsetVec,
            shoulder: pose.shoulder + offsetVec,
            hip: pose.hip + offsetVec,
            leftElbow: pose.leftElbow + offsetVec,
            leftHand: pose.leftHand + offsetVec,
            rightElbow: pose.rightElbow + offsetVec,
            rightHand: pose.rightHand + offsetVec,
            leftKnee: pose.leftKnee + offsetVec,
            leftFoot: pose.leftFoot + offsetVec,
            rightKnee: pose.rightKnee + offsetVec,
            rightFoot: pose.rightFoot + offsetVec
        )
        return Player(frame: newFrame, velocity: velocity, isGrounded: isGrounded, isClimbing: isClimbing, pose: newPose, color: color)
    }
}

extension Player {
    @MainActor
    func drawInParent() {
        if OverlayManager.shared.showHitboxes {
            // bounds
            NSColor.blue.setStroke()
            let rectangle = NSBezierPath(rect: frame)
            rectangle.lineWidth = 1
            rectangle.stroke()
        }

        // body, arms, and legs
        self.color.setStroke()

        // head
        let headRadius = (pose.headCenter - pose.shoulder).length()
        let stickman = NSBezierPath(
            // head
            ovalIn: .init(center: pose.headCenter, size: .init(width: headRadius*2, height: headRadius*2))
        )
        // from shoulder to hip
        stickman.move(to: pose.shoulder)
        stickman.line(to: pose.hip)
        // from hip to left leg
        stickman.line(to: pose.leftKnee)
        stickman.line(to: pose.leftFoot)
        // from hip to right leg
        stickman.move(to: pose.hip)
        stickman.line(to: pose.rightKnee)
        stickman.line(to: pose.rightFoot)
        // from shoulder to left arm
        stickman.move(to: pose.shoulder)
        stickman.line(to: pose.leftElbow)
        stickman.line(to: pose.leftHand)
        // from shoulder to right arm
        stickman.move(to: pose.shoulder)
        stickman.line(to: pose.rightElbow)
        stickman.line(to: pose.rightHand)

        // draw
        stickman.lineWidth = 2
        stickman.stroke()
    }
}
