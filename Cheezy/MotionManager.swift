//
//  MotionManager.swift
//  Cheezy — Core Motion wrapper.
//
//  NOTE: device motion (tilt / shake / flick) only works on a REAL device, not the
//  Simulator. Every screen that uses motion also has a touch fallback so the flow is
//  fully demoable in the Simulator (tap to grow on Make, drag to steer on Roll).
//

import CoreMotion
import Observation

@Observable
final class MotionManager {
    var tiltX: Double = 0      // -1 (left) … 1 (right), from gravity
    var flick: Double = 0      // upward flick impulse (decays)
    var shake: Double = 0      // shake energy (consumed by Make)

    private let mgr = CMMotionManager()
    private let queue = OperationQueue()

    func start() {
        guard mgr.isDeviceMotionAvailable else { return }
        mgr.deviceMotionUpdateInterval = 1.0 / 60.0
        mgr.startDeviceMotionUpdates(to: queue) { [weak self] motion, _ in
            guard let self, let m = motion else { return }
            let gx = m.gravity.x
            let a = m.userAcceleration
            let mag = abs(a.x) + abs(a.y) + abs(a.z)
            DispatchQueue.main.async {
                self.tiltX = max(-1, min(1, gx * 2.2))
                if a.y < -0.22 { self.flick = min(1, -a.y) }
                if mag > 1.1 { self.shake = min(1, mag - 0.9) }
            }
        }
    }

    func stop() { mgr.stopDeviceMotionUpdates() }
}
