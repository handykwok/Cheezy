//
//  ArtAssets.swift
//  Cheezy — bundled font registration + loose-resource image loader.
//
//  The two display fonts (Crayon Paper Demo, Crayola) and all photo cutouts / paper
//  textures live in `Art/` and are bundled automatically by the Xcode-16 file-system
//  synchronized group (no .pbxproj edit). Fonts are registered at launch straight from
//  the bundle via Core Text — no UIAppFonts/Info.plist entry required. Images are loaded
//  by URL so loose PNG/JPG resources resolve reliably, with an in-memory cache.
//

import SwiftUI
import CoreText
import UIKit

enum Art {
    /// Resolved PostScript names, filled by `registerFonts()`. Empty ⇒ use a system fallback.
    private(set) static var markerName = ""    // Crayon Paper Demo — display/marker (⚠ numerals broken)
    private(set) static var scratchName = ""   // Crayola — scratchy accent

    /// Register the bundled display fonts. Call once, at app launch.
    static func registerFonts() {
        markerName = register("CrayonPaperDemo") ?? ""
        scratchName = register("Crayola") ?? ""
    }

    private static func register(_ resource: String) -> String? {
        guard let url = resourceURL(resource, "ttf"),
              let data = try? Data(contentsOf: url),
              let provider = CGDataProvider(data: data as CFData),
              let cgFont = CGFont(provider) else { return nil }
        CTFontManagerRegisterGraphicsFont(cgFont, nil)   // ignore "already registered" on re-entry
        return cgFont.postScriptName as String?
    }

    // MARK: - Images (bundle resources, cached)
    private static var cache: [String: UIImage] = [:]
    static func image(_ name: String, ext: String = "png") -> UIImage? {
        if let c = cache[name] { return c }
        guard let url = resourceURL(name, ext),
              let img = UIImage(contentsOfFile: url.path) else { return nil }
        cache[name] = img
        return img
    }

    /// Synchronized groups normally flatten resources to the bundle root; check the `Art`
    /// subdirectory too in case the toolchain namespaces them.
    private static func resourceURL(_ name: String, _ ext: String) -> URL? {
        Bundle.main.url(forResource: name, withExtension: ext)
            ?? Bundle.main.url(forResource: name, withExtension: ext, subdirectory: "Art")
    }
}
