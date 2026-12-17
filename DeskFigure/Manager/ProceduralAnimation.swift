//
//  ProceduralAnimation.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 12/12/26.
//

import Foundation
import AppKit

extension NSPoint: @retroactive AdditiveArithmetic {
    public static func + (lhs: NSPoint, rhs: NSPoint) -> NSPoint {
        NSPoint(x: lhs.x + rhs.x, y: lhs.y + rhs.y)
    }

    public static func - (lhs: NSPoint, rhs: NSPoint) -> NSPoint {
        NSPoint(x: lhs.x - rhs.x, y: lhs.y - rhs.y)
    }

    static func * (lhs: NSPoint, rhs: Double) -> NSPoint {
        NSPoint(x: lhs.x * rhs, y: lhs.y * rhs)
    }

    func length() -> Double {
        hypot(x, y)
    }

    func normalized() -> NSPoint {
        let len = length()
        guard len > 1e-6 else { return NSPoint(x: 0, y: 0) }
        return NSPoint(x: x / len, y: y / len)
    }
}

typealias RectBounds = NSRect
typealias Vector2D = NSPoint

enum MotionMode {
    case idle
    case locomotion
    case climbing
    case rising
    case falling
}

struct StickmanPose: Hashable {
    var headCenter: Vector2D
    var shoulder: Vector2D
    var hip: Vector2D
    var leftElbow: Vector2D
    var leftHand: Vector2D
    var rightElbow: Vector2D
    var rightHand: Vector2D
    var leftKnee: Vector2D
    var leftFoot: Vector2D
    var rightKnee: Vector2D
    var rightFoot: Vector2D

    static let zero: StickmanPose = .init(
        headCenter: .zero,
        shoulder: .zero,
        hip: .zero,
        leftElbow: .zero,
        leftHand: .zero,
        rightElbow: .zero,
        rightHand: .zero,
        leftKnee: .zero,
        leftFoot: .zero,
        rightKnee: .zero,
        rightFoot: .zero
    )
}

final class ProceduralStickmanAnimator {
    // MARK: - State

    private var phase: Double = 0.0
    private var time: Double = 0.0
    private var facing: Double = 1.0                       // +1 right, -1 left
    private var climbDirection = Vector2D(x: 0, y: 1)      // last direction of climbing motionssas

    // Smoothed end-effector / torso targets. IK is solved from these every
    // frame, so bone lengths are always exact, even in the middle of a blend.
    private var hipPosition = Vector2D.zero
    private var shoulderPosition = Vector2D.zero
    private var leftFootTarget: Vector2D
    private var rightFootTarget: Vector2D
    private var leftHandTarget: Vector2D
    private var rightHandTarget: Vector2D
    private var initialized: Bool = false

    private let upperArmLength: Double
    private let lowerArmLength: Double
    private let upperLegLength: Double
    private let lowerLegLength: Double

    init(
        upperArmLength: Double,
        lowerArmLength: Double,
        upperLegLength: Double,
        lowerLegLength: Double
    ) {
        self.upperArmLength = upperArmLength
        self.lowerArmLength = lowerArmLength
        self.upperLegLength = upperLegLength
        self.lowerLegLength = lowerLegLength
        self.leftFootTarget = Vector2D(x: 0, y: 0)
        self.rightFootTarget = Vector2D(x: 0, y: 0)
        self.leftHandTarget = Vector2D(x: 0, y: 0)
        self.rightHandTarget = Vector2D(x: 0, y: 0)
    }

    func resolveMode(
        velocity: Vector2D,
        isGrounded: Bool,
        isClimbing: Bool
    ) -> MotionMode {
        if isClimbing {
            return .climbing
        }
        if isGrounded {
            if abs(velocity.x) < 15.0 {
                return .idle
            }
            return .locomotion
        }
        // Positive y is up, so velocity.y > 0 means rising.
        if velocity.y > 0.0 {
            return .rising
        }
        return .falling
    }

    // MARK: - Update

    func update(
        bounds: RectBounds,
        velocity: Vector2D,
        isGrounded: Bool,
        isClimbing: Bool,
        deltaTime: Double
    ) -> StickmanPose {
        let dt = max(0.0, min(deltaTime, 0.05))
        let mode = resolveMode(velocity: velocity, isGrounded: isGrounded, isClimbing: isClimbing)

        let speedRatioX = clamp(abs(velocity.x) / maxHorizontalVelocity, minVal: 0.0, maxVal: 1.0)
        let climbSpeed = hypot(velocity.x, velocity.y)
        let speedRatioClimb = clamp(climbSpeed / climbVelocity, minVal: 0.0, maxVal: 1.0)

        let angularRate: Double
        switch mode {
        case .locomotion:
            angularRate = 4.0 + speedRatioX * 14.0
        case .climbing:
            // Hold still on the wall when not actually moving.
            angularRate = climbSpeed > 5.0 ? 2.0 + speedRatioClimb * 10.0 : 0.0
        case .idle, .rising, .falling:
            angularRate = 0.0
        }

        phase += angularRate * dt
        if phase > Double.pi * 200.0 {
            phase = phase.truncatingRemainder(dividingBy: Double.pi * 2.0)
        }
        time += dt

        // Facing only matters in side view; climbing is a front view.
        if mode != .climbing, abs(velocity.x) > 15.0 {
            facing = velocity.x > 0 ? 1.0 : -1.0
        }
        if mode == .climbing, climbSpeed > 5.0 {
            climbDirection = Vector2D(x: velocity.x / climbSpeed, y: velocity.y / climbSpeed)
        }

        // 1. Desired torso / end-effector targets for this mode.
        let layout = makeLayout(bounds: bounds)
        var desired: Targets
        switch mode {
        case .idle:
            desired = idleTargets(layout)
        case .locomotion:
            desired = locomotionTargets(layout, speedRatio: speedRatioX)
        case .rising:
            let s = clamp(velocity.y / jumpVelocity, minVal: 0.0, maxVal: 1.0)
            desired = risingTargets(layout, riseRatio: s, speedRatio: speedRatioX)
        case .falling:
            let f = clamp(-velocity.y / 1000.0, minVal: 0.0, maxVal: 1.0)
            desired = fallingTargets(layout, fallRatio: f, speedRatio: speedRatioX)
        case .climbing:
            desired = climbingTargets(layout, speedRatio: speedRatioClimb)
        }

        // Feet never go below the floor outside of climbing.
        if mode != .climbing {
            desired.leftFoot.y = max(desired.leftFoot.y, layout.groundY)
            desired.rightFoot.y = max(desired.rightFoot.y, layout.groundY)
        }

        // 2. Smooth targets (snap on the first frame). Gait modes use a
        //    stiffer follow rate so foot lift and stride aren't mushy.
        if !initialized {
            hipPosition = desired.hip
            shoulderPosition = desired.shoulder
            leftFootTarget = desired.leftFoot
            rightFootTarget = desired.rightFoot
            leftHandTarget = desired.leftHand
            rightHandTarget = desired.rightHand
            initialized = true
        } else {
            let rate: Double = (mode == .locomotion || mode == .climbing) ? 45.0 : 25.0
            let t = 1.0 - exp(-rate * dt)
            hipPosition = lerp(hipPosition, desired.hip, t: t)
            shoulderPosition = lerp(shoulderPosition, desired.shoulder, t: t)
            leftFootTarget = lerp(leftFootTarget, desired.leftFoot, t: t)
            rightFootTarget = lerp(rightFootTarget, desired.rightFoot, t: t)
            leftHandTarget = lerp(leftHandTarget, desired.leftHand, t: t)
            rightHandTarget = lerp(rightHandTarget, desired.rightHand, t: t)
        }

        // 3. Head sits on top of the (smoothed) spine.
        let spineDir = (shoulderPosition - hipPosition).normalized()
        let head = shoulderPosition + spineDir * (layout.neckGap + layout.headRadius)

        // 4. Limb IK. "Outward" (nil bend) picks whichever solution puts the
        //    joint on the limb's own side of the body (front view).
        let leftArm = solveLimb(
            root: shoulderPosition, target: leftHandTarget,
            len1: upperArmLength, len2: lowerArmLength,
            bend: desired.armBend, outwardX: -1
        )
        let rightArm = solveLimb(
            root: shoulderPosition, target: rightHandTarget,
            len1: upperArmLength, len2: lowerArmLength,
            bend: desired.armBend, outwardX: 1
        )
        let leftLeg = solveLimb(
            root: hipPosition, target: leftFootTarget,
            len1: upperLegLength, len2: lowerLegLength,
            bend: desired.legBend, outwardX: -1
        )
        let rightLeg = solveLimb(
            root: hipPosition, target: rightFootTarget,
            len1: upperLegLength, len2: lowerLegLength,
            bend: desired.legBend, outwardX: 1
        )

        return StickmanPose(
            headCenter: head,
            shoulder: shoulderPosition,
            hip: hipPosition,
            leftElbow: leftArm.joint,
            leftHand: leftArm.endEffector,
            rightElbow: rightArm.joint,
            rightHand: rightArm.endEffector,
            leftKnee: leftLeg.joint,
            leftFoot: leftLeg.endEffector,
            rightKnee: rightLeg.joint,
            rightFoot: rightLeg.endEffector
        )
    }

    // MARK: - Layout

    private struct Layout {
        let centerX: Double
        let groundY: Double
        let width: Double
        let legReach: Double
        let armReach: Double
        let torso: Double
        let headRadius: Double
        let neckGap: Double
    }

    private struct Targets {
        var hip: Vector2D
        var shoulder: Vector2D
        var leftHand: Vector2D
        var rightHand: Vector2D
        var leftFoot: Vector2D
        var rightFoot: Vector2D
        /// Fixed bend direction (see solveTwoBoneIK), or nil to bend outward.
        var armBend: Double?
        var legBend: Double?
    }

    /// Derives body proportions from the bounds and the bone lengths. The
    /// torso takes whatever height is left after legs and head so the figure
    /// fills the box when standing.
    private func makeLayout(bounds: RectBounds) -> Layout {
        let height = Double(bounds.height)
        let legReach = upperLegLength + lowerLegLength
        let headRadius = height * 0.1
        let neckGap = height * 0.02
        let standingHip = legReach * 0.96
        let torso = max(height * 0.2, height - standingHip - 2.0 * headRadius - neckGap)
        return Layout(
            centerX: Double(bounds.midX),
            groundY: Double(bounds.minY),
            width: Double(bounds.width),
            legReach: legReach,
            armReach: upperArmLength + lowerArmLength,
            torso: torso,
            headRadius: headRadius,
            neckGap: neckGap
        )
    }

    private func shoulderAbove(hip: Vector2D, torso: Double, lean: Double) -> Vector2D {
        Vector2D(x: hip.x + sin(lean) * torso, y: hip.y + cos(lean) * torso)
    }

    // MARK: - Per-mode targets

    private func idleTargets(_ L: Layout) -> Targets {
        let f = facing
        let hip = Vector2D(x: L.centerX, y: L.groundY + L.legReach * 0.96)
        var shoulder = shoulderAbove(hip: hip, torso: L.torso, lean: 0)
        shoulder.y += sin(time * 2.2) * 0.4 // breathing

        let foot = L.width * 0.14
        let handY = shoulder.y - L.armReach * 0.93
        let sway = sin(time * 1.7) * 0.3

        return Targets(
            hip: hip,
            shoulder: shoulder,
            leftHand: Vector2D(x: shoulder.x - L.width * 0.2 + sway, y: handY),
            rightHand: Vector2D(x: shoulder.x + L.width * 0.2 - sway, y: handY),
            leftFoot: Vector2D(x: L.centerX - foot, y: L.groundY),
            rightFoot: Vector2D(x: L.centerX + foot, y: L.groundY),
            armBend: -f, // elbows back
            legBend: f   // knees forward
        )
    }

    private func locomotionTargets(_ L: Layout, speedRatio r: Double) -> Targets {
        let f = facing
        let p = phase

        // Body: crouches and leans into the run, bobs twice per cycle, and is
        // highest at mid-stance (when one foot passes under the hip).
        let bobAmp = L.legReach * 0.04
        let bob = bobAmp * (1.0 - cos(2.0 * p)) * 0.5
        let hipHeight = L.legReach * (0.93 - 0.10 * r) + bob
        let hip = Vector2D(x: L.centerX, y: L.groundY + hipHeight)
        let shoulder = shoulderAbove(hip: hip, torso: L.torso, lean: f * r * 0.3)

        // Legs: foot moves forward while lifted (swing, sin > 0) and back
        // along the ground (stance, sin < 0).
        let strideHalf = L.legReach * (0.12 + 0.38 * r)
        let stepHeight = L.legReach * (0.08 + 0.22 * r)

        func footTarget(_ ph: Double) -> Vector2D {
            let forward = -cos(ph)
            let lift = max(0.0, sin(ph))
            return Vector2D(
                x: hip.x + f * strideHalf * forward,
                y: L.groundY + lift * stepHeight
            )
        }

        // Arms: each swings opposite to the leg on its own side. Reach
        // shortens (elbows bend more) as speed increases.
        let swing = L.armReach * (0.20 + 0.35 * r)
        let reachFrac = 0.92 - 0.38 * r

        func handTarget(_ forward: Double) -> Vector2D {
            Vector2D(
                x: shoulder.x + f * swing * forward,
                y: shoulder.y - L.armReach * reachFrac + L.armReach * 0.15 * r * forward
            )
        }

        return Targets(
            hip: hip,
            shoulder: shoulder,
            leftHand: handTarget(cos(p)),   // opposite of left leg's -cos(p)
            rightHand: handTarget(-cos(p)),
            leftFoot: footTarget(p),
            rightFoot: footTarget(p + Double.pi),
            armBend: -f,
            legBend: f
        )
    }

    /// Jump takeoff: extended and stretched while moving fast, tucking as the
    /// rise slows toward the apex. Left leg is always the "lead" leg.
    private func risingTargets(_ L: Layout, riseRatio s: Double, speedRatio r: Double) -> Targets {
        let f = facing
        let tuck = 1.0 - s
        let hip = Vector2D(x: L.centerX, y: L.groundY + L.legReach * 0.96)
        let shoulder = shoulderAbove(hip: hip, torso: L.torso, lean: f * r * 0.12)

        let leadFoot = hip + Vector2D(
            x: f * L.legReach * (0.05 + 0.30 * tuck),
            y: -L.legReach * (0.95 - 0.45 * tuck)
        )
        let trailFoot = hip + Vector2D(
            x: -f * L.legReach * (0.15 + 0.10 * s),
            y: -L.legReach * (0.90 - 0.40 * tuck)
        )

        let handY = L.armReach * (0.55 + 0.40 * s)
        return Targets(
            hip: hip,
            shoulder: shoulder,
            leftHand: shoulder + Vector2D(x: -L.width * 0.25, y: handY),
            rightHand: shoulder + Vector2D(x: L.width * 0.25, y: handY),
            leftFoot: leadFoot,
            rightFoot: trailFoot,
            armBend: nil,
            legBend: f
        )
    }

    /// Falling: legs reach down and splay slightly for the landing, arms flail
    /// out and up with a fast flutter that grows with fall speed.
    private func fallingTargets(_ L: Layout, fallRatio fall: Double, speedRatio r: Double) -> Targets {
        let f = facing
        let hip = Vector2D(x: L.centerX, y: L.groundY + L.legReach * 0.96)
        let shoulder = shoulderAbove(hip: hip, torso: L.torso, lean: f * r * 0.12)

        let leadFoot = hip + Vector2D(
            x: f * L.legReach * 0.12,
            y: -L.legReach * (0.80 + 0.15 * fall)
        )
        let trailFoot = hip + Vector2D(
            x: -f * L.legReach * 0.14,
            y: -L.legReach * (0.85 + 0.12 * fall)
        )

        let spread = L.width * (0.45 + 0.20 * fall)
        let baseY = L.armReach * (0.30 + 0.30 * fall)
        let flutter = L.armReach * 0.08 * fall

        return Targets(
            hip: hip,
            shoulder: shoulder,
            leftHand: shoulder + Vector2D(x: -spread, y: baseY + sin(time * 18.0) * flutter),
            rightHand: shoulder + Vector2D(x: spread, y: baseY + sin(time * 18.0 + Double.pi) * flutter),
            leftFoot: leadFoot,
            rightFoot: trailFoot,
            armBend: nil,
            legBend: f
        )
    }

    /// Front-view climbing. Limbs hold a spread "on the wall" rest pose and
    /// each one cycles back and forth along the direction of travel, so the
    /// same code handles up, down and sideways motion. Contralateral gait:
    /// left hand moves with right foot.
    private func climbingTargets(_ L: Layout, speedRatio r: Double) -> Targets {
        let p = phase
        let d = climbDirection

        let hip = Vector2D(x: L.centerX, y: L.groundY + L.legReach * 0.85)
        var shoulder = shoulderAbove(hip: hip, torso: L.torso, lean: 0)
        shoulder.x -= sin(p) * L.width * 0.04 * r // shoulders lean toward the reaching hand

        let handAmp = L.armReach * 0.28
        let footAmp = L.legReach * 0.22

        let handRest = L.armReach * 0.62
        let footRest = L.legReach * 0.78

        // Offset along travel direction: -cos(phase) reaches forward during
        // the "swing" half, then pulls back (relative to the body) while gripping.
        func offset(_ amp: Double, _ ph: Double) -> Vector2D {
            d * (-amp * cos(ph))
        }

        return Targets(
            hip: hip,
            shoulder: shoulder,
            leftHand: shoulder + Vector2D(x: -L.width * 0.25, y: handRest) + offset(handAmp, p),
            rightHand: shoulder + Vector2D(x: L.width * 0.25, y: handRest) + offset(handAmp, p + Double.pi),
            leftFoot: hip + Vector2D(x: -L.width * 0.2, y: -footRest) + offset(footAmp, p + Double.pi),
            rightFoot: hip + Vector2D(x: L.width * 0.2, y: -footRest) + offset(footAmp, p),
            armBend: nil,
            legBend: nil
        )
    }

    // MARK: - IK helpers

    /// bend == nil: solve both ways and keep the one whose joint is farthest
    /// toward `outwardX` (-1 = left of the body, +1 = right).
    private func solveLimb(
        root: Vector2D,
        target: Vector2D,
        len1: Double,
        len2: Double,
        bend: Double?,
        outwardX: Double
    ) -> (joint: Vector2D, endEffector: Vector2D) {
        if let b = bend {
            return solveTwoBoneIK(root: root, target: target, len1: len1, len2: len2, bendDirection: b)
        }
        let a = solveTwoBoneIK(root: root, target: target, len1: len1, len2: len2, bendDirection: 1.0)
        let b = solveTwoBoneIK(root: root, target: target, len1: len1, len2: len2, bendDirection: -1.0)
        return a.joint.x * outwardX >= b.joint.x * outwardX ? a : b
    }

    private func solveTwoBoneIK(
        root: Vector2D,
        target: Vector2D,
        len1: Double,
        len2: Double,
        bendDirection: Double
    ) -> (joint: Vector2D, endEffector: Vector2D) {
        let delta = target - root
        let maxReach = max(0.5, (len1 + len2) - 0.01)
        let minReach = abs(len1 - len2) + 0.01
        let rawDist = delta.length()
        let clampedDist = clamp(rawDist, minVal: minReach, maxVal: maxReach)

        // Default downward direction in up-right positive coordinates is (0, -1).
        let dir = rawDist > 1e-6 ? delta.normalized() : Vector2D(x: 0, y: -1)
        let clampedTarget = root + dir * clampedDist

        let cosAngle1 = clamp(
            (len1 * len1 + clampedDist * clampedDist - len2 * len2) / (2.0 * len1 * clampedDist),
            minVal: -1.0,
            maxVal: 1.0
        )
        let angle1 = acos(cosAngle1)
        let baseAngle = atan2(dir.y, dir.x)
        let jointAngle = baseAngle + bendDirection * angle1

        let joint = Vector2D(
            x: root.x + cos(jointAngle) * len1,
            y: root.y + sin(jointAngle) * len1
        )

        return (joint, clampedTarget)
    }

    private func lerp(_ a: Vector2D, _ b: Vector2D, t: Double) -> Vector2D {
        a + (b - a) * clamp(t, minVal: 0.0, maxVal: 1.0)
    }

    private func clamp(_ value: Double, minVal: Double, maxVal: Double) -> Double {
        min(max(value, minVal), maxVal)
    }
}
