//
//  GameStore.swift
//  Cheezy — app state + on-device record history (no backend, no accounts).
//

import SwiftUI
import Observation

@Observable
final class GameStore {
    var runs: [RunRecord] = []
    var cheese = Cheese()

    // v2: schema changed (cheese now has variety/eyes/accessory/aura; record gains
    // topSpeed + grass + a CheeseStyle snapshot), so the key is bumped from v1.
    private let key = "cheezy.runs.v2"

    init() { load() }

    var best: RunRecord? { runs.max { $0.distance < $1.distance } }

    /// Saves a finished run. Returns true if it's a new personal best.
    @discardableResult
    func finish(_ r: RunRecord) -> Bool {
        let prevBest = best?.distance ?? -1
        runs.append(r)
        save()
        return r.distance > prevBest
    }

    private func save() {
        if let d = try? JSONEncoder().encode(runs) {
            UserDefaults.standard.set(d, forKey: key)
        }
    }
    private func load() {
        if let d = UserDefaults.standard.data(forKey: key),
           let v = try? JSONDecoder().decode([RunRecord].self, from: d) {
            runs = v
        }
    }
}
