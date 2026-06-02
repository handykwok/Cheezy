//
//  Models.swift
//  Cheezy — WEIRDCORE data model (design-file-2).
//

import Foundation

enum Outcome: String, Codable, Hashable {
    case escaped, tumbled
    /// Big stamp on the Result screen.
    var shout: String { self == .escaped ? "escaped!" : "splat!" }
    /// Small stamp in the album.
    var tag: String { self == .escaped ? "escaped" : "splat" }
}

enum Variety: String, Codable, CaseIterable, Hashable {
    case cheddar, gouda, brie, emmental, parmesan
}

enum EyeLook: String, Codable, CaseIterable, Hashable {
    case down, mid, up, left
    /// Pupil position as a fraction of the eye (top-left origin) — mirrors components.jsx.
    var dir: (x: Double, y: Double) {
        switch self {
        case .down: return (0.28, 0.55)
        case .mid:  return (0.29, 0.34)
        case .up:   return (0.28, 0.12)
        case .left: return (0.08, 0.34)
        }
    }
}

enum Accessory: String, Codable, CaseIterable, Hashable {
    case none, crown, party, shades, halo, bow
}

/// Background-vibe swatch chosen on Decorate. UI-free; the colour mapping lives in the
/// DesignSystem layer (CRTheme), so Models has no dependency on SwiftUI.
enum Aura: String, Codable, CaseIterable, Hashable {
    case cyan, pink, acid, cheese, purple, bone
}

/// The cheese's look — snapshotted into each RunRecord so the album shows the exact roller.
struct CheeseStyle: Codable, Equatable, Hashable {
    var variety: Variety = .cheddar
    var eyes: EyeLook = .down
    var accessory: Accessory = .crown
    var auraRaw: String = Aura.cyan.rawValue
    var name: String = "sir rolls-a-lot"
    var region: String = "stroud"

    var aura: Aura { Aura(rawValue: auraRaw) ?? .cyan }
}

/// In-progress cheese (size set by shaking, look set on Decorate).
struct Cheese: Codable, Equatable {
    var size: Double = 0.6           // 0…1, grown by shaking
    var style: CheeseStyle = CheeseStyle()
}

struct RunRecord: Codable, Identifiable, Hashable {
    var id = UUID()
    var distance: Int
    var time: Double
    var topSpeed: Int
    var grass: Int                   // "% grass eaten" flavour stat
    var outcome: Outcome
    var date: Date
    var style: CheeseStyle
}
