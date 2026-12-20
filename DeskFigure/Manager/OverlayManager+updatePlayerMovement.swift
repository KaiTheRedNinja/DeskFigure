//
//  OverlayManager+updatePlayerMovement.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 10/12/26.
//

import SwiftUI
import Element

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
    func updatePlayerMovement(dt: TimeInterval, playerHolder: inout PlayerHolder) {
        //        print("Currently pressed buttons: \(pressedKeys)")
        var player = playerHolder.player
        player.actionableHitbox = nil // clear actionable hitbox - will be filled later

        defer {
            player.pose = playerHolder.animator.update(
                bounds: player.frame,
                velocity: .init(x: player.velocity.width, y: player.velocity.height),
                isGrounded: player.isGrounded,
                isClimbing: player.isClimbing,
                deltaTime: dt
            )
            playerHolder.player = player
            updateRects()
        }

        // 1. Apply player input
        // 2. Apply jump impulse and gravity
        // 3. Apply drag
        // 4. Determine new position
        // 5. Determine if, between the new position and the ground, there is a ground tile.
        // 6. If there is, set velocity to 0 and move the player to where the ground tile was.

        var isClimbing: Bool = false
        defer { player.isClimbing = isClimbing }

        // Player input and jump impulse
        var hAccel: CGFloat = 0
        if keys.isKeyDown(playerHolder.controls.left) { hAccel -= horizontalAcceleration*dt }
        if keys.isKeyDown(playerHolder.controls.right) { hAccel += horizontalAcceleration*dt }
        if keys.isKeyDown(playerHolder.controls.jump) {
            if isInClimbablePosition(oldFrame: player.frame) {
                player.velocity.height = climbVelocity
                isClimbing = true
            } else if player.isGrounded {
                player.velocity.height = jumpVelocity
                player.isGrounded = false
            }
        }
        let fazeThroughGround = keys.isKeyDown(playerHolder.controls.fall)
        let openUnderneath = keys.wasKeyJustPressed(playerHolder.controls.press)
        player.velocity = .init( // cap horizontal velocity
            width: clip(min: -maxHorizontalVelocity, player.velocity.width + hAccel, max: maxHorizontalVelocity),
            height: player.velocity.height
        )

        // if any buttons are pressed, release the player from the mouse
        if !keys.pressedKeys.intersection(playerHolder.controls.keys).isEmpty {
            player.isGrabbed = false
        }

        // gravity does not apply during a climb or during a grab
        if !isClimbing && !player.isGrabbed {
            if player.velocity.height > 0 {
                player.velocity.height -= gravityUp*dt
            } else {
                player.velocity.height -= gravityDown*dt
            }
        }

        // drag only applies when not controlling the player's horizontal motion, OR the acceleration is opposite the velocity, AND not being dragged
        if !player.isGrabbed,
           keys.pressedKeys.intersection([playerHolder.controls.left, playerHolder.controls.right]).isEmpty ||
           hAccel*player.velocity.width < 0 {
            if player.velocity.width > 0 {
                // player moving to the right, decelerate to the left
                player.velocity.width = max(1e-6, player.velocity.width - deceleration*dt)
            } else if player.velocity.width < 0 {
                player.velocity.width = min(-1e-6, player.velocity.width + deceleration*dt)
            }
        }

        // get new position
        let oldFrame = player.frame
        var newFrame = NSRect(
            origin: .init(
                x: oldFrame.origin.x + player.velocity.width*dt,
                y: oldFrame.origin.y + player.velocity.height*dt
            ),
            size: oldFrame.size
        )
        // ensure it does not collide horizontally
        if let horizontalCollidedNewRect = checkHorizontalObstacles(newFrame: newFrame, oldFrame: oldFrame) {
            player.velocity.width = 0
            newFrame = horizontalCollidedNewRect
        }

        // if falling (or instructed to faze), update for a falling player
        // note that the user cannot fall while climbing or grabbed
        if !player.isGrabbed, !isClimbing, (player.velocity.height <= 0) || (player.isGrounded && fazeThroughGround) {
            updateFallingPlayer(
                player: &player,
                playerID: playerHolder.id,
                newFrame: newFrame,
                oldFrame: oldFrame,
                fazeThroughGround: fazeThroughGround
            )
        } else {
            player.frame = newFrame
        }

        // check the nodes at the feet of the stickman, determine if they have an action. If so, highlight them.
        // if the user has specified `openUnderneath`, then open underneath them.

        // We perform hit tests in the following order:
        // 1. The element directly below the feet of the stickman
        // 2. The element directly above the feet of the stickman
        let hitTestPoints = [
            CGPoint(x: player.frame.midX, y: player.frame.minY - player.frame.width/3), // below feet
            CGPoint(x: player.frame.midX, y: player.frame.minY + player.frame.width/3)  // above feet
        ]

        let elementObstacles = self.obstacles.compactMap { $0 as? ElementObstacle }
        let actionNo = keys.modifiers.contains(.shift) ? 1 : 0

        var elementWithActions: (ElementObstacle)?
        for hitPoint in hitTestPoints {
            let intersectingElements = elementObstacles
                .filter { $0.frame.contains(hitPoint) && max($0.frame.height, $0.frame.width) < 100 } // less than 100x100
                .sorted { $0.frame.area < $1.frame.area } // smallest first

            // go through them, exit on first hit
            for element in intersectingElements where actionNo < element.element.actions.count {
                elementWithActions = element
                break
            }

            if elementWithActions != nil { break }
        }

        guard let elementWithActions else { return }
        // highlight the element
        player.actionableHitbox = elementWithActions.frame

        guard openUnderneath else { return }
        // perform the action if requested
        Task { @ElementActor in
            do {
                let elemNode = elementWithActions.element
                let axElement = elemNode.element
                try axElement.performAction(elemNode.actions[actionNo])
            } catch {
                print("Could not perform the action: \(error)")
            }
        }
    }

    func isInClimbablePosition(oldFrame: NSRect) -> Bool {
        // user must currently be inside the left or right half of a rectangle
        // and that rectangle must be at least as tall as the player
        var foundPole = false
        for obstacle in obstacles where obstacle.frame.intersects(oldFrame) && obstacle.frame.height > oldFrame.height {
            let wallXLevels = [obstacle.frame.minX, obstacle.frame.maxX]
            if wallXLevels.contains(where: { oldFrame.minX <= $0 && $0 <= oldFrame.maxX }) {
                foundPole = true
                break
            }
        }
        return foundPole
    }

    /// Checks if an obstacle in the horizontal direction would collide with the player
    func checkHorizontalObstacles(newFrame: NSRect, oldFrame: NSRect) -> NSRect? {
        guard newFrame.size == oldFrame.size, newFrame.minX != oldFrame.minX else { return nil }

        // player is moving sideways. Check the "smear frame", which is the area covered by the side of the player in the direction of motion.
        let isMovingLeft = newFrame.minX < oldFrame.minX
        let minY = min(newFrame.minY, oldFrame.minY) + 2
        let maxY = max(newFrame.maxY, oldFrame.maxY) - 2
        let smearRect = if isMovingLeft {
            NSRect(minX: newFrame.minX, minY: minY, maxX: oldFrame.maxX, maxY: maxY)
        } else {
            NSRect(minX: oldFrame.minX, minY: minY, maxX: newFrame.maxX, maxY: maxY)
        }

        // ensure that the player did not cross any boundaries. If it did, move the player to the side of it.
        var leftMostX: CGFloat = .infinity
        var rightMostX: CGFloat = -.infinity
        for obstacle in self.obstacles where obstacle.solidSides && obstacle.frame.intersects(smearRect) {
            let wallXLevels = [obstacle.frame.minX, obstacle.frame.maxX]
            for wallXLevel in wallXLevels where smearRect.minX < wallXLevel && wallXLevel < smearRect.maxX {
                leftMostX = min(leftMostX, wallXLevel)
                rightMostX = max(rightMostX, wallXLevel)
            }
        }
        if isMovingLeft, rightMostX != -.infinity {
            // moving left but left siade blocked, move the frame to the right
            return NSRect(origin: .init(x: rightMostX, y: newFrame.minY), size: newFrame.size)
        } else if leftMostX != .infinity {
            // moving right but right side blocked, move the frame to the left
            return NSRect(origin: .init(x: leftMostX - newFrame.width, y: newFrame.minY), size: newFrame.size)
        }
        return nil // no collision
    }

    func updateFallingPlayer(player: inout Player, playerID: PlayerHolder.ID, newFrame: NSRect, oldFrame: NSRect, fazeThroughGround: Bool) {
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
            let allObstacles = obstacles + players.compactMap { $0.id != playerID ? $0.player : nil }
            for obstacle in allObstacles where obstacle.frame.intersects(smearRect) {
                // the obstacle intersects! Determine if the floor is squeezed between the two layers
                let floorYLevels = [obstacle.frame.maxY, obstacle.frame.minY]
                for floorYLevel in floorYLevels where
                    (smearRect.minY <= floorYLevel && floorYLevel <= smearRect.maxY) &&
                    (highestIntersectingYLevel == nil || floorYLevel > highestIntersectingYLevel!)
                {
                    highestIntersectingYLevel = floorYLevel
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
