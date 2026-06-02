//
//  RollViewModel.swift
//  Cheezy — the roll game loop.
//
//  First-person descent: you ARE the cheese. Controls (Iteration-2):
//   • HORIZONTAL tilt steers left/right to dodge obstacles (non-linear: gentle = drift, hard = whip).
//   • VERTICAL tilt changes speed — tilt forward to go faster, back to slow down.
//  3 lives — every collision costs one. Reach the escape distance → ESCAPED; lose all lives → SPLAT.
//
//  Iteration-2 tuning baked in here:
//   • #14 a bigger cheese (more shaking) rolls slower — `sizeFactor`.
//   • #15 the scenery changes every 500 m — `zone` (the view swaps the background).
//

import SwiftUI
import Observation
import Combine

@Observable
final class RollViewModel {
    struct Obstacle: Identifiable {
        let id = UUID()
        var lane: Double          // -1 … 1 across the hill
        var z: Double             // 0 (far, horizon) … 1 (at the player)
        var img: String?          // nil ⇒ grass tuft
        var passed = false
    }

    // HUD / published state
    var distance: Double = 0
    var speedKmh: Int = 0
    var topSpeed: Int = 0
    var time: Double = 0
    var cheeseX: Double = 0        // -1 … 1 screen position
    var lives: Int = startLives
    var obstacles: [Obstacle] = []
    var finished = false
    var outcome: Outcome = .tumbled
    var hitToken: Int = 0          // increments on each collision (view observes → flash/bonk)
    var dragSteer: Double? = nil   // Simulator fallback: horizontal drag (-1 … 1)
    var dragSpeed: Double? = nil   // Simulator fallback: vertical drag (-1 slow … 1 fast)

    /// Scenery zone — changes every 300 m, escalating toward red (feedback #15 / #11).
    var zone: Int { Int(distance / Self.zoneLength) }

    // tuning
    static let startLives = 3
    static let zoneLength: Double = 300
    private let escapeDist: Double = 800
    private let hitWidth: Double = 0.30
    private let steerGain: Double = 4.6
    private let steerExp: Double = 1.6
    private let pitchGain: Double = 2.4

    private let obImgs = ["fall-man-blue", "fall-woman-peach", "run-woman-pink", "fall-boy"]
    private var imgCursor = 0
    private var timer: AnyCancellable?
    private var speed: Double = 18
    private var spawn: Double = 0
    private var collisions = 0
    private var sizeFactor: Double = 1      // <1 when the cheese is big (feedback #14)
    private var basePitch: Double? = nil
    private weak var motion: MotionManager?

    /// `size` is the shaken cheese size 0…1 — a bigger cheese rolls slower.
    func start(_ motion: MotionManager, size: Double) {
        self.motion = motion
        sizeFactor = 1 - min(1, max(0, size)) * 0.4   // size 1 ⇒ 60% speed
        distance = 0; time = 0; cheeseX = 0; lives = Self.startLives
        obstacles = []; finished = false; speed = 18; spawn = 0
        collisions = 0; topSpeed = 0; hitToken = 0; basePitch = nil
        timer = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.tick(1.0 / 60.0) }
    }

    func stop() { timer?.cancel(); timer = nil }

    private func tick(_ dt: Double) {
        guard !finished else { return }
        time += dt
        // feedback #10 — the hill gets faster every 50 m (higher cap + quicker acceleration).
        let tier = Double(Int(distance / 50))
        let cap = min(150, 58 + tier * 5)
        speed = min(cap, speed + dt * (5 + tier * 0.5))

        // feedback #5 — VERTICAL tilt controls speed (forward = faster, back = slower).
        if basePitch == nil, let p = motion?.pitch, p != 0 { basePitch = p }
        let pitchDelta = (motion?.pitch ?? 0) - (basePitch ?? (motion?.pitch ?? 0))
        let speedInput = max(-1, min(1, dragSpeed ?? (-pitchDelta * pitchGain)))   // tilt top away → faster
        let v = max(12, min(cap + 12, speed * (1 + speedInput * 0.8) * sizeFactor))   // #14 big cheese = slower
        distance += v * dt * 0.16                          // → metres
        speedKmh = max(0, Int(v))
        topSpeed = max(topSpeed, speedKmh)

        // feedback #5/#3 — HORIZONTAL tilt steers to dodge (non-linear response).
        let raw = max(-1.3, min(1.3, dragSteer ?? (motion?.tiltX ?? 0)))
        let curved = (raw < 0 ? -1.0 : 1.0) * pow(abs(raw), steerExp)
        cheeseX = max(-1, min(1, cheeseX + curved * steerGain * dt))

        for i in obstacles.indices { obstacles[i].z += dt * (0.45 + v / 180) }
        for i in obstacles.indices where !obstacles[i].passed && obstacles[i].z >= 0.9 {
            obstacles[i].passed = true
            if abs(obstacles[i].lane - cheeseX) < hitWidth {
                lives -= 1
                collisions += 1
                hitToken += 1
                speed = max(16, speed - 18)                // recoil
                if lives <= 0 { end(.tumbled); return }
            }
        }
        obstacles.removeAll { $0.z > 1.25 }

        spawn += dt * v
        if spawn > 55 {
            spawn = 0
            let useImg = Bool.random()
            let img = useImg ? obImgs[imgCursor % obImgs.count] : nil
            if useImg { imgCursor += 1 }
            obstacles.append(Obstacle(lane: .random(in: -0.85...0.85), z: 0, img: img))
        }

        if distance >= escapeDist { end(.escaped) }
    }

    private func end(_ o: Outcome) {
        outcome = o
        finished = true
        stop()
    }

    func record(style: CheeseStyle) -> RunRecord {
        let grass = min(98, 18 + collisions * 20 + Int.random(in: 0...18))
        return RunRecord(distance: Int(distance), time: time, topSpeed: topSpeed,
                         grass: grass, outcome: outcome, date: Date(), style: style)
    }
}
