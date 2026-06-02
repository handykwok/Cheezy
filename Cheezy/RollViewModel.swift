//
//  RollViewModel.swift
//  Cheezy — the roll game loop.
//
//  Endless first-person descent: you ARE the cheese. Steer (tilt / drag) to dodge
//  obstacles rushing up from the vanishing point; flick to speed up. Distance is the
//  score. 3 stumbles ends the run. ESCAPED if you got far (≥250 m), else TUMBLED.
//

import SwiftUI
import Observation
import Combine

@Observable
final class RollViewModel {
    struct Obstacle: Identifiable {
        let id = UUID()
        var lane: Double         // 0…100 across the hill
        var z: Double            // 0 (far, at horizon) … 1 (at the player)
        var kind: Int            // 0 log · 1 rock · 2 fence · 3 grass
        var passed = false
    }

    var distance: Double = 0
    var speedKmh: Int = 0
    var time: Double = 0
    var cheeseX: Double = 0       // -1…1 screen position
    var stumbles: Int = 0
    var obstacles: [Obstacle] = []
    var finished = false
    var dragSteer: Double? = nil  // Simulator / touch fallback

    private var timer: AnyCancellable?
    private var speed: Double = 18
    private var spawn: Double = 0
    private weak var motion: MotionManager?

    func start(_ motion: MotionManager) {
        self.motion = motion
        distance = 0; time = 0; cheeseX = 0; stumbles = 0
        obstacles = []; finished = false; speed = 18; spawn = 0
        timer = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.tick(1.0 / 60.0) }
    }

    func stop() { timer?.cancel(); timer = nil }

    private func tick(_ dt: Double) {
        guard !finished else { return }
        time += dt
        speed = min(78, speed + dt * 8.5)             // accelerates → harder
        let boost = (motion?.flick ?? 0) * 28
        motion?.flick *= 0.88                          // decay the flick
        let v = speed + boost
        distance += v * dt * 0.92 * 0.1                // → metres
        speedKmh = max(0, Int(v))

        let steer = dragSteer ?? (motion?.tiltX ?? 0)
        cheeseX = max(-1, min(1, cheeseX + steer * dt * 2.4))

        for i in obstacles.indices { obstacles[i].z += dt * (0.45 + v / 180) }
        for i in obstacles.indices where !obstacles[i].passed && obstacles[i].z >= 0.9 {
            obstacles[i].passed = true
            let laneX = (obstacles[i].lane - 50) / 50   // -1…1
            if abs(laneX - cheeseX) < 0.28 {
                stumbles += 1
                speed = max(16, speed - 16)
                if stumbles >= 3 { finished = true; stop() }
            }
        }
        obstacles.removeAll { $0.z > 1.25 }

        spawn += dt * v
        if spawn > 55 {
            spawn = 0
            obstacles.append(Obstacle(lane: .random(in: 8...92), z: 0, kind: .random(in: 0..<4)))
        }
    }

    func record() -> RunRecord {
        RunRecord(distance: Int(distance), time: time,
                  outcome: Int(distance) >= 250 ? .escaped : .tumbled, date: Date())
    }
}
