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
    var actionableHitbox: NSRect? = nil

    var solidSides: Bool { false }
    var hitboxColor: NSColor { .clear }
    var hasAdditionalUI: Bool { true }

    init(
        frame: NSRect,
        velocity: NSSize,
        isGrounded: Bool = false,
        isClimbing: Bool = false,
        isGrabbed: Bool = false,
        pose: StickmanPose,
        color: NSColor,
        actionableHitbox: NSRect? = nil
    ) {
        self.frame = frame
        self.velocity = velocity
        self.isGrounded = isGrounded
        self.isClimbing = isClimbing
        self.isGrabbed = isGrabbed
        self.pose = pose
        self.color = color
        self.actionableHitbox = actionableHitbox
    }

    var searchRegion: NSRect {
        let lhsSearch = frame.width * (velocity.width < 0 ? 5 : 1)
        let rhsSearch = frame.width * (velocity.width > 0 ? 5 : 1)
        let topSearch = frame.height * (velocity.height > 0 ? 5 : 1)
        let btmSearch = frame.height * (velocity.height != 0 ? 5 : 1)

        return NSRect(center: frame.center, xNeg: lhsSearch, xPos: rhsSearch, yNeg: btmSearch, yPos: topSearch)
    }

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
        let newActionableHitbox: NSRect? = if let actionableHitbox {
            NSRect(origin: actionableHitbox.origin + offsetVec, size: actionableHitbox.size)
        } else { nil }
        return Player(
            frame: newFrame,
            velocity: velocity,
            isGrounded: isGrounded,
            isClimbing: isClimbing,
            pose: newPose,
            color: color,
            actionableHitbox: newActionableHitbox
        )
    }
}

extension Player {
    @MainActor
    func drawInParent() {
        // draw the actionable hitbox
        if let actionableHitbox {
            ArbitraryRect(
                frame: actionableHitbox,
                lineWidth: 2.0,
                showFrameText: false,
                fillColor: self.color.withAlphaComponent(0.2),
                renderColor: self.color
            ).drawInParent()
        }

        // set the colour for the body
        if OverlayManager.shared.captureInput {
            self.color.setStroke()
        } else {
            var h: CGFloat = 0
            var s: CGFloat = 0
            var v: CGFloat = 0
            self.color.getHue(&h, saturation: &s, brightness: &v, alpha: nil)
            NSColor(hue: h, saturation: s*0.5, brightness: v*0.5, alpha: 1).setStroke() // desaturate when not active
        }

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
