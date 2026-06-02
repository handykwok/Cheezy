//
//  MotionManager.swift
//  Cheezy — Core Motion wrapper.
//
//  NOTE: device motion (tilt / shake) only works on a REAL device, not the Simulator.
//  Motion screens also have touch fallbacks so the flow is demoable in the Simulator
//  (tap to grow on Make; drag to steer + change speed on Roll).
//
//  Roll controls (Iteration-2): HORIZONTAL tilt steers to dodge (`tiltX`); VERTICAL tilt
//  changes speed (`pitch`, used as a delta from the start-of-run baseline). `tiltY` drives
//  the gyroscope eye-gaze on Home.
//

import CoreMotion
import Observation

@Observable
final class MotionManager {
    var tiltX: Double = 0      // gravity.x → steer + horizontal eye gaze (-1.3…1.3)
    var tiltY: Double = 0      // gravity.y (normalised) → vertical eye gaze (-1…1)
    var pitch: Double = 0      // attitude.pitch (radians) → roll speed (forward/back tilt)
    var shake: Double = 0      // shake energy (consumed by Make)

    private let mgr = CMMotionManager()
    private let queue = OperationQueue()

    func start() {
        guard mgr.isDeviceMotionAvailable else { return }
        mgr.deviceMotionUpdateInterval = 1.0 / 60.0
        mgr.startDeviceMotionUpdates(to: queue) { [weak self] motion, _ in
            guard let self, let m = motion else { return }
            let g = m.gravity
            let a = m.userAcceleration
            let mag = abs(a.x) + abs(a.y) + abs(a.z)
            let p = m.attitude.pitch
            DispatchQueue.main.async {
                self.tiltX = max(-1.3, min(1.3, g.x * 1.6))
                self.tiltY = max(-1, min(1, (g.y + 0.55) * 2.2))   // ~0 at a natural hold angle
                self.pitch = p
                if mag > 1.1 { self.shake = min(1, mag - 0.9) }
            }
        }
    }

    func stop() { mgr.stopDeviceMotionUpdates() }
}
