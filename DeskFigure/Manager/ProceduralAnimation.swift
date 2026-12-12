//
//  ProceduralAnimation.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 12/12/26.
//

import Foundation
import AppKit

extension NSPoint {
    static func + (lhs: NSPoint, rhs: NSPoint) -> NSPoint {
        NSPoint(x: lhs.x + rhs.x, y: lhs.y + rhs.y)
    }

    static func - (lhs: NSPoint, rhs: NSPoint) -> NSPoint {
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
    private var phase: Double = 0.0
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
            angularRate = 2.0 + speedRatioClimb * 10.0
        case .idle, .rising, .falling:
            angularRate = 0.0
        }

        phase += angularRate * dt
        if phase > Double.pi * 200.0 {
            phase = phase.truncatingRemainder(dividingBy: Double.pi * 2.0)
        }

        let facing: Double = {
            if abs(velocity.x) > 1.0 {
                return velocity.x >= 0.0 ? 1.0 : -1.0
            }
            return 1.0
        }()

        // In up-right positive coordinates, hip sits above minY and shoulder sits above hip.
        let hipBase = Vector2D(x: bounds.midX, y: bounds.minY + bounds.height * 0.44)
        let torsoHeight = bounds.height * 0.28

        let leanOffset: Double = {
            switch mode {
            case .locomotion:
                let baseLean = facing * speedRatioX * 3.0
                let bobLean = sin(phase * 2.0) * 0.4
                return baseLean + bobLean
            case .climbing:
                return facing * 1.5
            case .rising:
                return facing * 2.0
            case .falling:
                return -facing * 2.0
            case .idle:
                return sin(phase) * 0.3
            }
        }()

        let shoulder = Vector2D(x: hipBase.x + leanOffset, y: hipBase.y + torsoHeight)
        let headRadius = max(4.0, bounds.height * 0.10)
        let headCenter = Vector2D(
            x: shoulder.x + leanOffset * 0.5,
            y: shoulder.y + headRadius + 2.5
        )

        let desiredLeftFoot: Vector2D
        let desiredRightFoot: Vector2D
        let desiredLeftHand: Vector2D
        let desiredRightHand: Vector2D

        let groundY = bounds.minY + 1.0

        switch mode {
        case .idle:
            let breathe = sin(phase * 2.0) * 0.8
            desiredLeftFoot = Vector2D(x: hipBase.x - 5.0, y: groundY)
            desiredRightFoot = Vector2D(x: hipBase.x + 5.0, y: groundY)
            desiredLeftHand = Vector2D(x: shoulder.x - 6.0, y: shoulder.y - 11.0 + breathe)
            desiredRightHand = Vector2D(x: shoulder.x + 6.0, y: shoulder.y - 11.0 - breathe)

        case .locomotion:
            let strideX = min(11.0, bounds.width * 0.36)
            let liftY = min(7.0, bounds.height * 0.14)

            let lSin = sin(phase)
            let lCos = cos(phase)
            let rSin = sin(phase + Double.pi)
            let rCos = cos(phase + Double.pi)

            // Lift foot upward (+y) when cos(phase) > 0, and clamp to groundY on stance.
            desiredLeftFoot = Vector2D(
                x: hipBase.x + lSin * strideX,
                y: groundY + max(0.0, lCos) * liftY
            )
            desiredRightFoot = Vector2D(
                x: hipBase.x + rSin * strideX,
                y: groundY + max(0.0, rCos) * liftY
            )
            desiredLeftHand = Vector2D(
                x: shoulder.x + rSin * strideX * 0.75,
                y: shoulder.y - 10.0 + abs(rCos) * 2.0
            )
            desiredRightHand = Vector2D(
                x: shoulder.x + lSin * strideX * 0.75,
                y: shoulder.y - 10.0 + abs(lCos) * 2.0
            )

        case .climbing:
            let reachX = facing * min(8.5, bounds.width * 0.28)
            let climbY = min(8.0, bounds.height * 0.16)

            let lSin = sin(phase)
            let lCos = cos(phase)
            let rSin = sin(phase + Double.pi)
            let rCos = cos(phase + Double.pi)

            desiredLeftHand = Vector2D(
                x: shoulder.x + reachX,
                y: shoulder.y + 2.0 + lSin * climbY
            )
            desiredRightHand = Vector2D(
                x: shoulder.x + reachX,
                y: shoulder.y + 2.0 + rSin * climbY
            )
            desiredLeftFoot = Vector2D(
                x: hipBase.x + reachX * 0.75,
                y: hipBase.y - 9.0 + rSin * climbY + max(0.0, -rCos) * 2.0
            )
            desiredRightFoot = Vector2D(
                x: hipBase.x + reachX * 0.75,
                y: hipBase.y - 9.0 + lSin * climbY + max(0.0, -lCos) * 2.0
            )

        case .rising:
            desiredLeftFoot = Vector2D(x: hipBase.x - facing * 4.0, y: hipBase.y - 9.0)
            desiredRightFoot = Vector2D(x: hipBase.x + facing * 6.0, y: hipBase.y - 6.0)
            desiredLeftHand = Vector2D(x: shoulder.x - facing * 6.0, y: shoulder.y - 5.0)
            desiredRightHand = Vector2D(x: shoulder.x + facing * 8.0, y: shoulder.y + 4.0)

        case .falling:
            desiredLeftFoot = Vector2D(x: hipBase.x - facing * 5.5, y: hipBase.y - 10.0)
            desiredRightFoot = Vector2D(x: hipBase.x + facing * 4.5, y: hipBase.y - 12.0)
            desiredLeftHand = Vector2D(x: shoulder.x - facing * 8.5, y: shoulder.y + 3.0)
            desiredRightHand = Vector2D(x: shoulder.x + facing * 8.5, y: shoulder.y + 3.0)
        }

        if !initialized {
            leftFootTarget = desiredLeftFoot
            rightFootTarget = desiredRightFoot
            leftHandTarget = desiredLeftHand
            rightHandTarget = desiredRightHand
            initialized = true
        } else {
            let blend = 1.0 - exp(-18.0 * dt)
            leftFootTarget = lerp(leftFootTarget, desiredLeftFoot, t: blend)
            rightFootTarget = lerp(rightFootTarget, desiredRightFoot, t: blend)
            leftHandTarget = lerp(leftHandTarget, desiredLeftHand, t: blend)
            rightHandTarget = lerp(rightHandTarget, desiredRightHand, t: blend)
        }

        // With +y up, bending knees forward when facing right (+x) corresponds to a negative angle offset.
        let leftArm = solveTwoBoneIK(
            root: shoulder,
            target: leftHandTarget,
            len1: upperArmLength,
            len2: lowerArmLength,
            bendDirection: facing
        )
        let rightArm = solveTwoBoneIK(
            root: shoulder,
            target: rightHandTarget,
            len1: upperArmLength,
            len2: lowerArmLength,
            bendDirection: facing
        )
        let leftLeg = solveTwoBoneIK(
            root: hipBase,
            target: leftFootTarget,
            len1: upperLegLength,
            len2: lowerLegLength,
            bendDirection: -facing
        )
        let rightLeg = solveTwoBoneIK(
            root: hipBase,
            target: rightFootTarget,
            len1: upperLegLength,
            len2: lowerLegLength,
            bendDirection: -facing
        )

        return StickmanPose(
            headCenter: headCenter,
            shoulder: shoulder,
            hip: hipBase,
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
