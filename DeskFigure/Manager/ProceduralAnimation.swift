//
//  ProceduralAnimation.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 12/12/26.
//

import Foundation
import AppKit

struct Vector2D {
    var x: Double
    var y: Double

    static func + (lhs: Vector2D, rhs: Vector2D) -> Vector2D {
        Vector2D(x: lhs.x + rhs.x, y: lhs.y + rhs.y)
    }

    static func - (lhs: Vector2D, rhs: Vector2D) -> Vector2D {
        Vector2D(x: lhs.x - rhs.x, y: lhs.y - rhs.y)
    }

    static func * (lhs: Vector2D, rhs: Double) -> Vector2D {
        Vector2D(x: lhs.x * rhs, y: lhs.y * rhs)
    }

    func length() -> Double {
        hypot(x, y)
    }

    func normalized() -> Vector2D {
        let len = length()
        guard len > 1e-6 else { return Vector2D(x: 0, y: 0) }
        return Vector2D(x: x / len, y: y / len)
    }
}

typealias RectBounds = NSRect

enum MotionMode {
    case idle
    case locomotion
    case climbing
    case rising
    case falling
}

struct StickmanPose {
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

    var pose: StickmanPose?

    init(
        upperArmLength: Double = 14.0,
        lowerArmLength: Double = 14.0,
        upperLegLength: Double = 18.0,
        lowerLegLength: Double = 18.0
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
            if abs(velocity.x) < 12.0 {
                return .idle
            }
            return .locomotion
        }
        if velocity.y < 0.0 {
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
    ) {
        self.pose = updating(
            bounds: bounds,
            velocity: velocity,
            isGrounded: isGrounded,
            isClimbing: isClimbing,
            deltaTime: deltaTime
        )
    }

    func updating(
        bounds: RectBounds,
        velocity: Vector2D,
        isGrounded: Bool,
        isClimbing: Bool,
        deltaTime: Double
    ) -> StickmanPose {
        let dt = max(0.0, min(deltaTime, 0.05))
        let mode = resolveMode(velocity: velocity, isGrounded: isGrounded, isClimbing: isClimbing)

        let speedMetric: Double
        switch mode {
        case .locomotion:
            speedMetric = abs(velocity.x) * 0.08
        case .climbing:
            let climbSpeed = hypot(velocity.x, velocity.y)
            speedMetric = max(climbSpeed * 0.08, 2.0)
        case .idle, .rising, .falling:
            speedMetric = 0.0
        }

        phase += speedMetric * dt
        if phase > Double.pi * 200.0 {
            phase = phase.truncatingRemainder(dividingBy: Double.pi * 2.0)
        }

        let facing: Double = {
            if abs(velocity.x) > 1.0 {
                return velocity.x >= 0.0 ? 1.0 : -1.0
            }
            return 1.0
        }()

        let hipBase = Vector2D(x: bounds.midX, y: bounds.minY + bounds.height * 0.62)
        let torsoHeight = bounds.height * 0.30
        let leanOffset: Double = {
            switch mode {
            case .locomotion:
                return clamp(velocity.x * 0.03, minVal: -8.0, maxVal: 8.0)
            case .climbing:
                return facing * 2.0
            case .rising:
                return facing * 3.0
            case .falling:
                return -facing * 3.0
            case .idle:
                return sin(phase) * 0.5
            }
        }()

        let shoulder = Vector2D(x: hipBase.x + leanOffset, y: hipBase.y - torsoHeight)
        let headRadius = max(6.0, bounds.height * 0.10)
        let headCenter = Vector2D(
            x: shoulder.x + leanOffset * 0.4,
            y: shoulder.y - headRadius - 4.0
        )

        let desiredLeftFoot: Vector2D
        let desiredRightFoot: Vector2D
        let desiredLeftHand: Vector2D
        let desiredRightHand: Vector2D

        switch mode {
        case .idle:
            let breathe = sin(phase * 2.0) * 1.5
            desiredLeftFoot = Vector2D(x: hipBase.x - 8.0, y: min(bounds.maxY, hipBase.y + 24.0))
            desiredRightFoot = Vector2D(x: hipBase.x + 8.0, y: min(bounds.maxY, hipBase.y + 24.0))
            desiredLeftHand = Vector2D(x: shoulder.x - 10.0, y: shoulder.y + 18.0 + breathe)
            desiredRightHand = Vector2D(x: shoulder.x + 10.0, y: shoulder.y + 18.0 - breathe)

        case .locomotion:
            let strideX = min(18.0, bounds.width * 0.45)
            let liftY = min(12.0, bounds.height * 0.16)
            let footGroundY = min(bounds.maxY, hipBase.y + 24.0)

            let lSin = sin(phase)
            let lCos = cos(phase)
            let rSin = sin(phase + Double.pi)
            let rCos = cos(phase + Double.pi)

            desiredLeftFoot = Vector2D(
                x: hipBase.x + lSin * strideX,
                y: footGroundY - max(0.0, lCos) * liftY
            )
            desiredRightFoot = Vector2D(
                x: hipBase.x + rSin * strideX,
                y: footGroundY - max(0.0, rCos) * liftY
            )
            desiredLeftHand = Vector2D(
                x: shoulder.x + rSin * strideX * 0.85,
                y: shoulder.y + 16.0 - abs(rCos) * 4.0
            )
            desiredRightHand = Vector2D(
                x: shoulder.x + lSin * strideX * 0.85,
                y: shoulder.y + 16.0 - abs(lCos) * 4.0
            )

        case .climbing:
            let reachX = facing * min(12.0, bounds.width * 0.35)
            let climbY = min(14.0, bounds.height * 0.18)

            let lSin = sin(phase)
            let lCos = cos(phase)
            let rSin = sin(phase + Double.pi)
            let rCos = cos(phase + Double.pi)

            desiredLeftHand = Vector2D(
                x: shoulder.x + reachX,
                y: shoulder.y - 6.0 + lSin * climbY
            )
            desiredRightHand = Vector2D(
                x: shoulder.x + reachX,
                y: shoulder.y - 6.0 + rSin * climbY
            )
            desiredLeftFoot = Vector2D(
                x: hipBase.x + reachX * 0.8,
                y: hipBase.y + 16.0 + rSin * climbY + max(0.0, -rCos) * 4.0
            )
            desiredRightFoot = Vector2D(
                x: hipBase.x + reachX * 0.8,
                y: hipBase.y + 16.0 + lSin * climbY + max(0.0, -lCos) * 4.0
            )

        case .rising:
            desiredLeftFoot = Vector2D(x: hipBase.x - facing * 6.0, y: hipBase.y + 16.0)
            desiredRightFoot = Vector2D(x: hipBase.x + facing * 10.0, y: hipBase.y + 12.0)
            desiredLeftHand = Vector2D(x: shoulder.x - facing * 10.0, y: shoulder.y + 8.0)
            desiredRightHand = Vector2D(x: shoulder.x + facing * 12.0, y: shoulder.y - 6.0)

        case .falling:
            desiredLeftFoot = Vector2D(x: hipBase.x - facing * 9.0, y: hipBase.y + 18.0)
            desiredRightFoot = Vector2D(x: hipBase.x + facing * 7.0, y: hipBase.y + 21.0)
            desiredLeftHand = Vector2D(x: shoulder.x - facing * 14.0, y: shoulder.y - 4.0)
            desiredRightHand = Vector2D(x: shoulder.x + facing * 14.0, y: shoulder.y - 4.0)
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

        let leftArm = solveTwoBoneIK(
            root: shoulder,
            target: leftHandTarget,
            len1: upperArmLength,
            len2: lowerArmLength,
            bendDirection: -facing
        )
        let rightArm = solveTwoBoneIK(
            root: shoulder,
            target: rightHandTarget,
            len1: upperArmLength,
            len2: lowerArmLength,
            bendDirection: -facing
        )
        let leftLeg = solveTwoBoneIK(
            root: hipBase,
            target: leftFootTarget,
            len1: upperLegLength,
            len2: lowerLegLength,
            bendDirection: facing
        )
        let rightLeg = solveTwoBoneIK(
            root: hipBase,
            target: rightFootTarget,
            len1: upperLegLength,
            len2: lowerLegLength,
            bendDirection: facing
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
        let maxReach = max(1.0, (len1 + len2) - 0.01)
        let minReach = abs(len1 - len2) + 0.01
        let rawDist = delta.length()
        let clampedDist = clamp(rawDist, minVal: minReach, maxVal: maxReach)

        let dir = rawDist > 1e-6 ? delta.normalized() : Vector2D(x: 0, y: 1)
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
