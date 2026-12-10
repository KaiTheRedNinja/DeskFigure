//
//  OverlayManager+updatePlayerMovement.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 10/12/26.
//

import SwiftUI
import Input

let horizontalAcceleration: CGFloat = 5000
let jumpVelocity: CGFloat = 750
let climbVelocity: CGFloat = 300
let maxHorizontalVelocity: CGFloat = 750
let deceleration: CGFloat = 8000
let gravityUp: CGFloat = 2800
let gravityDown: CGFloat = gravityUp * 1.5
let snapTolerance: CGFloat = 10

extension OverlayManager {
    /// Updates player movement
    func updatePlayerMovement(dt: TimeInterval) {
        print("Currently pressed buttons: \(pressedKeys)")

        defer { updateRects() }

        // update obstacle rects at 10Hz. Any faster and we will start to face issues.
        timeSinceLastAccessibilityUpdate += dt
        if timeSinceLastAccessibilityUpdate > 0.1 {
            timeSinceLastAccessibilityUpdate = 0
            Task {
                await showRects(intersecting: NSScreen.screenToAccessibility(rect: player.searchRegion))
            }
        }

        // 1. Apply player input
        // 2. Apply jump impulse and gravity
        // 3. Apply drag
        // 4. Determine new position
        // 5. Determine if, between the new position and the ground, there is a ground tile.
        // 6. If there is, set velocity to 0 and move the player to where the ground tile was.

        // Player input and jump impulse
        if pressedKeys.contains(.keyboardA) { player.velocity.width -= horizontalAcceleration*dt }
        if pressedKeys.contains(.keyboardD) { player.velocity.width += horizontalAcceleration*dt }
        if pressedKeys.contains(.keyboardSpace), player.isGrounded {
            player.velocity.height = jumpVelocity
            player.isGrounded = false
        }
        let fazeThroughGround = pressedKeys.contains(.keyboardS)
        let climbing = pressedKeys.contains(.keyboardW)
        player.velocity = .init( // cap horizontal velocity
            width: clip(min: -maxHorizontalVelocity, player.velocity.width, max: maxHorizontalVelocity),
            height: player.velocity.height
        )

        // gravity
        if player.velocity.height > 0 {
            player.velocity.height -= gravityUp*dt
        } else {
            player.velocity.height -= gravityDown*dt
        }

        // drag
        if (pressedKeys.isEmpty && player.isGrounded) || climbing {
            if player.velocity.width > 0 {
                // player moving to the right, decelerate to the left
                player.velocity.width = max(0, player.velocity.width - deceleration*dt)
            } else if player.velocity.width < 0 {
                player.velocity.width = min(0, player.velocity.width + deceleration*dt)
            }
        }

        // get new position
        let oldFrame = player.frame
        let newFrame = NSRect(
            origin: .init(
                x: oldFrame.origin.x + player.velocity.width*dt,
                y: oldFrame.origin.y + player.velocity.height*dt
            ),
            size: oldFrame.size
        )

        // if climbing, update for a climbing player
        if climbing {
            let climbingFrame = NSRect(
                origin: .init(
                    x: oldFrame.origin.x + player.velocity.width*dt,
                    y: oldFrame.origin.y + climbVelocity*dt
                ),
                size: oldFrame.size
            )
            // user must currently be inside the left or right half of a rectangle
            var foundPole = false
            for obstacle in elements where obstacle.frame.intersects(climbingFrame) {
                let wallXLevels = [obstacle.frame.minX, obstacle.frame.maxX]
                if wallXLevels.contains(where: { climbingFrame.minX <= $0 && $0 <= climbingFrame.maxX }) {
                    foundPole = true
                    break
                }
            }
            if foundPole {
                // found a pole, update position!
                player.frame = climbingFrame
                player.velocity.height = climbVelocity
                player.isClimbing = true
                return
            } else {
                // no longer climbing
                player.isClimbing = false
                // we exit so that we can check if we will fall through the ground
            }
        } else {
            player.isClimbing = false
        }

        // if falling (or instructed to faze), update for a falling player
        if (player.velocity.height <= 0) || (player.isGrounded && fazeThroughGround) {
            updateFallingPlayer(newFrame: newFrame, oldFrame: oldFrame, fazeThroughGround: fazeThroughGround)
        } else {
            player.frame = newFrame
        }
    }

    func updateFallingPlayer(newFrame: NSRect, oldFrame: NSRect, fazeThroughGround: Bool) {
        // player is moving down. Check the "smear frame", which is the area covered by the bottom of the player
        let smearRect = NSRect(
            minX: min(newFrame.minX, oldFrame.minX),
            minY: newFrame.minY,
            maxX: max(newFrame.maxX, oldFrame.maxX),
            maxY: oldFrame.minY + (player.isGrounded ? snapTolerance : 0)
        )
        var highestIntersectingYLevel: CGFloat?
        if smearRect.minY < 0 {
            highestIntersectingYLevel = 0 // ensure it doesn't fall below the ground
        }
        if !fazeThroughGround {
            for obstacle in elements where obstacle.frame.intersects(smearRect) {
                // the obstacle intersects! Determine if the floor is squeezed between the two layers
                let floorYLevels = [obstacle.frame.maxY, obstacle.frame.minY]
                for floorYLevel in floorYLevels where smearRect.minY <= floorYLevel && floorYLevel <= smearRect.maxY {
                    highestIntersectingYLevel = max(highestIntersectingYLevel ?? -.infinity, floorYLevel)
                }
            }
        }
        guard let highestIntersectingYLevel else {
            // did not intersect with anything, not grounded
            player.isGrounded = false
            player.frame = newFrame
            return
        }

        // player did intersect something, move them to that y-level and mark as grounded
        let adjustedFrame = NSRect(
            origin: .init(x: newFrame.minX, y: highestIntersectingYLevel),
            size: newFrame.size
        )
        player.isGrounded = true
        player.velocity.height = 0
        player.frame = adjustedFrame
    }
}
