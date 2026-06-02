//
//  Models.swift
//  Cheezy
//

import Foundation

enum Outcome: String, Codable, Hashable {
    case escaped = "ESCAPED"
    case tumbled = "TUMBLED"
    var display: String { rawValue + "!" }
}

struct RunRecord: Codable, Identifiable, Hashable {
    var id = UUID()
    var distance: Int
    var time: Double
    var outcome: Outcome
    var date: Date
}

struct Sticker: Codable, Identifiable, Hashable {
    var id = UUID()
    var glyph: String
    var x: Double          // 0…1 fraction of the canvas
    var y: Double
    var rot: Double
    var colorHex: String
}

struct WrapStyle: Codable, Equatable {
    var ribbonHex: String = "AC3527"
    var pattern: String = "plain"      // plain · stripe · dot · gingham
    var stickers: [Sticker] = []
    var name: String = ""
    var region: String = ""
}

struct Cheese: Codable, Equatable {
    var size: Double = 0.6             // 0…1 (grown by shaking)
    var wrap: WrapStyle = WrapStyle()
}
