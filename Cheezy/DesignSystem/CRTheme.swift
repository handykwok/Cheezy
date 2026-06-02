//
//  CRTheme.swift
//  Cheezy — WEIRDCORE design system (from design-file-2 / "Cheese Roll").
//
//  Aged-paper grounds · Y2K sour primaries · hard sticker shadows (0-blur, offset ink) ·
//  photo cutouts · googly eyes · marker/crayon display type · typewriter numbers ·
//  ransom titles · marker scribbles. Tokens map 1:1 to colors_and_type.css + paper-craft.css.
//
//  ⚠ Numbers NEVER use the marker face (its numerals are broken) — always CRFont.type/.score.
//

import SwiftUI
import UIKit

// MARK: - Color tokens (auto light / dark)
// On ShapeStyle so `.crInk` resolves in .foregroundStyle/.fill/.stroke; also `Color.crInk`.
extension ShapeStyle where Self == Color {
    static var crPaper: Color    { crDyn(0xF3EAD2, 0x241A30) }   // screen ground
    static var crBone: Color     { crDyn(0xFBF6E7, 0x322447) }   // cards / sheets
    static var crCream: Color    { crDyn(0xECE5D2, 0x2C2233) }
    static var crInk: Color      { crDyn(0x1B1305, 0xF6EDD6) }   // text + ALL outlines
    static var crInkSoft: Color  { crDyn(0x5C5443, 0xB9AD93) }
    static var crInkGhost: Color { crDyn(0x9A9078, 0x8D8266) }
    static var crCheese: Color   { Color(crRGB: 0xFFC01D) }
    static var crCheeseDeep: Color { Color(crRGB: 0xE89A00) }
    static var crAcid: Color     { Color(crRGB: 0xA7D818) }
    static var crGrass: Color    { Color(crRGB: 0x6FAE12) }
    static var crGrassDeep: Color { Color(crRGB: 0x4D7E0C) }
    static var crCyan: Color     { crDyn(0x43C6E8, 0x3A8FB0) }
    static var crSky: Color      { crDyn(0x86D4EE, 0x2A2350) }
    static var crPink: Color     { Color(crRGB: 0xFF5DA8) }
    static var crHot: Color      { Color(crRGB: 0xFF3B1C) }
    static var crBlue: Color     { Color(crRGB: 0x283ED6) }
    static var crPurple: Color   { Color(crRGB: 0x8246E6) }
    static var crNavy: Color     { Color(crRGB: 0x161A4F) }
}

// `Aura` is declared in the Models layer (UI-free); the DesignSystem owns its colour mapping.
extension Aura {
    var color: Color {
        switch self {
        case .cyan: return .crCyan;   case .pink: return .crPink;   case .acid: return .crAcid
        case .cheese: return .crCheese; case .purple: return .crPurple; case .bone: return .crBone
        }
    }
}

extension Color {
    init(hex: String) {
        var h = hex; if h.hasPrefix("#") { h.removeFirst() }
        var v: UInt64 = 0; Scanner(string: h).scanHexInt64(&v)
        self = Color(crRGB: UInt(v))
    }
    init(crRGB v: UInt) {
        self = Color(red: Double((v >> 16) & 0xFF) / 255,
                     green: Double((v >> 8) & 0xFF) / 255,
                     blue: Double(v & 0xFF) / 255)
    }
}

private func crDyn(_ light: UInt, _ dark: UInt) -> Color {
    Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(crRGB: dark) : UIColor(crRGB: light) })
}
private extension UIColor {
    convenience init(crRGB v: UInt) {
        self.init(red: CGFloat((v >> 16) & 0xFF) / 255,
                  green: CGFloat((v >> 8) & 0xFF) / 255,
                  blue: CGFloat(v & 0xFF) / 255, alpha: 1)
    }
}

// MARK: - Fonts
// marker/scratch come from the bundled TTFs (registered at launch); the Google-CDN faces
// (Anton/Archivo Black/Shantell Sans/Courier Prime) fall back to weight-matched system fonts.
enum CRFont {
    /// Big bold marker headlines + labels/buttons. NEVER for numbers.
    static func display(_ s: CGFloat) -> Font {
        Art.markerName.isEmpty ? .system(size: s, weight: .heavy, design: .rounded)
                               : .custom(Art.markerName, size: s)
    }
    static func marker(_ s: CGFloat) -> Font { display(s) }
    /// Scratchy crayon accent — eyebrows, logo, stamps.
    static func scratch(_ s: CGFloat) -> Font {
        Art.scratchName.isEmpty ? .system(size: s, weight: .black, design: .default)
                                : .custom(Art.scratchName, size: s)
    }
    /// Anton / Archivo Black substitute — loud impact caps (safe for numbers).
    static func impact(_ s: CGFloat) -> Font { .system(size: s, weight: .black, design: .default) }
    /// Shantell Sans substitute — body / UI.
    static func body(_ s: CGFloat) -> Font { .system(size: s, weight: .semibold, design: .rounded) }
    /// Courier Prime substitute — meta / stamps (typewriter).
    static func type(_ s: CGFloat) -> Font { .system(size: s, weight: .bold, design: .monospaced) }
    /// Typewriter numbers, tabular.
    static func score(_ s: CGFloat) -> Font { .system(size: s, weight: .bold, design: .monospaced).monospacedDigit() }
}

// MARK: - Screen scaffold (gradient ground + paper grain + hidden nav bar)
struct PaperGrain: View {
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        GeometryReader { geo in
            if let ui = Art.image("paper", ext: "jpg") {
                Image(uiImage: ui).resizable(resizingMode: .tile)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .blendMode(scheme == .dark ? .screen : .multiply)
                    .opacity(scheme == .dark ? 0.16 : 0.42)
            }
        }
        .allowsHitTesting(false)
    }
}

struct WeirdScreen<Bg: View, Content: View>: View {
    private let background: Bg
    private let content: Content
    init(@ViewBuilder background: () -> Bg, @ViewBuilder content: () -> Content) {
        self.background = background(); self.content = content()
    }
    var body: some View {
        ZStack {
            background.ignoresSafeArea()
            PaperGrain().ignoresSafeArea()
            content
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }
}

// MARK: - Cutout (bundled photo sticker with hard shadow + vector fallback)
struct StickerShadow: ViewModifier {
    var sticker: Bool
    @ViewBuilder func body(content: Content) -> some View {
        if sticker {
            content
                .shadow(color: .white, radius: 0.6, x: 0, y: 0)
                .shadow(color: .black.opacity(0.38), radius: 0, x: 4, y: 6)
        } else {
            content.shadow(color: .black.opacity(0.34), radius: 0, x: 3, y: 5)
        }
    }
}

struct Cutout: View {
    var name: String
    var width: CGFloat
    var sticker: Bool = false
    var rotation: Double = 0
    var flip: Bool = false
    var body: some View {
        Group {
            if let ui = Art.image(name) {
                Image(uiImage: ui).resizable().scaledToFit()
            } else {
                // never render blank: a vector cheese-ish disc stands in
                Circle().fill(.crCheese)
                    .overlay(Circle().strokeBorder(.crInk, lineWidth: max(3, width * 0.04)))
            }
        }
        .frame(width: width)
        .scaleEffect(x: flip ? -1 : 1, y: 1)
        .rotationEffect(.degrees(rotation))
        .modifier(StickerShadow(sticker: sticker))
    }
}

// MARK: - Googly eyes
struct GooglyEyes: View {
    var size: CGFloat
    var gap: CGFloat
    var look: EyeLook = .down
    var wob: Bool = true
    /// Continuous pupil direction (-1…1 each axis). When set (e.g. from the gyroscope on Home),
    /// it overrides the discrete `look` and the idle jitter so the eyes track device tilt live.
    var gaze: CGSize? = nil
    @State private var jit = false
    var body: some View {
        HStack(spacing: gap) { eye(0); eye(1) }
            .onAppear {
                guard wob, gaze == nil else { return }
                withAnimation(.easeInOut(duration: 0.16).repeatForever(autoreverses: true)) { jit = true }
            }
    }
    private func eye(_ i: Int) -> some View {
        let pupil = size * 0.42
        let ox: CGFloat, oy: CGFloat
        if let g = gaze {
            let maxOff = (size - pupil) / 2 * 0.86
            ox = max(-1, min(1, g.width)) * maxOff + (i == 1 ? size * 0.02 : 0)
            oy = max(-1, min(1, g.height)) * maxOff
        } else {
            let d = look.dir
            ox = d.x * size + pupil / 2 - size / 2 + (i == 1 ? size * 0.02 : 0)
            oy = d.y * size + pupil / 2 - size / 2
        }
        let wobble = wob && jit && gaze == nil
        return Circle().fill(.white)
            .overlay(
                Circle().fill(.crInk).frame(width: pupil, height: pupil)
                    .offset(x: ox, y: oy)
                    .offset(x: wobble ? 0.7 : 0, y: wobble ? -0.7 : 0)
                    .animation(.easeOut(duration: 0.12), value: ox)
            )
            .overlay(Circle().strokeBorder(.crInk, lineWidth: max(2, size * 0.09)))
            .frame(width: size, height: size)
            .shadow(color: .black.opacity(0.3), radius: 0, x: 2, y: 3)
    }
}

// MARK: - Accessories (drawn stickers)
struct AccessoryView: View {
    var kind: Accessory
    var size: CGFloat
    var body: some View {
        switch kind {
        case .none:  EmptyView()
        case .crown: crown
        case .party: party
        case .shades: shades
        case .halo:  halo
        case .bow:   bow
        }
    }
    private var crown: some View {
        CrayonCanvas(boxW: 100, boxH: 56, renderW: size * 0.6) { ctx, s in
            let p = poly([(8,52),(4,14),(28,34),(50,6),(72,34),(96,14),(92,52)], s, close: true)
            ctx.fill(p, with: .color(.crCheese))
            ctx.stroke(p, with: .color(.crInk), style: line(3.5, s))
            let j = Path(ellipseIn: CGRect(x: 45 * s.x, y: 15 * s.y, width: 10 * s.x, height: 10 * s.y))
            ctx.fill(j, with: .color(.crPink)); ctx.stroke(j, with: .color(.crInk), lineWidth: 3 * s.x)
        }
    }
    private var party: some View {
        CrayonCanvas(boxW: 60, boxH: 80, renderW: size * 0.42) { ctx, s in
            let p = poly([(30,4),(52,70),(8,70)], s, close: true)
            ctx.fill(p, with: .color(.crCyan)); ctx.stroke(p, with: .color(.crInk), style: line(3.5, s))
            ctx.stroke(seg([(14,52),(46,52)], s), with: .color(.crPink), style: line(5, s))
            ctx.stroke(seg([(20,34),(40,34)], s), with: .color(.crPink), style: line(5, s))
            let pom = Path(ellipseIn: CGRect(x: 23 * s.x, y: -1 * s.y, width: 14 * s.x, height: 14 * s.y))
            ctx.fill(pom, with: .color(.crPink)); ctx.stroke(pom, with: .color(.crInk), lineWidth: 3 * s.x)
        }
    }
    private var shades: some View {
        CrayonCanvas(boxW: 120, boxH: 44, renderW: size * 0.62) { ctx, s in
            let l = roundRect(4, 6, 50, 28, s); let r = roundRect(66, 6, 50, 28, s)
            ctx.fill(l, with: .color(.crInk)); ctx.fill(r, with: .color(.crInk))
            ctx.stroke(seg([(54,12),(66,12)], s), with: .color(.crInk), style: line(5, s))
            ctx.stroke(seg([(10,14),(20,17)], s), with: .color(.white), style: line(3, s))
            ctx.stroke(seg([(76,14),(86,17)], s), with: .color(.white), style: line(3, s))
        }
    }
    private var halo: some View {
        CrayonCanvas(boxW: 100, boxH: 40, renderW: size * 0.6) { ctx, s in
            let e = Path(ellipseIn: CGRect(x: 10 * s.x, y: 7 * s.y, width: 80 * s.x, height: 26 * s.y))
            ctx.stroke(e, with: .color(.crCheese), lineWidth: 7 * s.x)
            ctx.stroke(e, with: .color(.crInk.opacity(0.4)), lineWidth: 2 * s.x)
        }
    }
    private var bow: some View {
        CrayonCanvas(boxW: 90, boxH: 56, renderW: size * 0.5) { ctx, s in
            let l = poly([(45,28),(8,8),(14,48)], s, close: true)
            let r = poly([(45,28),(82,8),(76,48)], s, close: true)
            ctx.fill(l, with: .color(.crPink)); ctx.stroke(l, with: .color(.crInk), style: line(3.5, s))
            ctx.fill(r, with: .color(.crPink)); ctx.stroke(r, with: .color(.crInk), style: line(3.5, s))
            let k = roundRect(38, 20, 14, 16, s)
            ctx.fill(k, with: .color(.crHot)); ctx.stroke(k, with: .color(.crInk), lineWidth: 3 * s.x)
        }
    }
}

/// Where an accessory sits relative to the cheese centre.
func accessoryOffset(_ a: Accessory, _ size: CGFloat) -> CGFloat {
    switch a {
    case .none:   return 0
    case .shades: return -size * 0.10
    case .party:  return -size * 0.62
    default:      return -size * 0.52
    }
}

/// Tiny Canvas wrapper that fixes a viewBox and renders at `renderW`.
struct CrayonCanvas: View {
    var boxW: CGFloat; var boxH: CGFloat; var renderW: CGFloat
    var draw: (inout GraphicsContext, CGPoint) -> Void   // CGPoint carries the (sx, sy) scale
    var body: some View {
        Canvas { ctx, size in draw(&ctx, CGPoint(x: size.width / boxW, y: size.height / boxH)) }
            .frame(width: renderW, height: renderW * boxH / boxW)
    }
}
private func poly(_ pts: [(CGFloat, CGFloat)], _ s: CGPoint, close: Bool) -> Path {
    var p = Path(); guard let f = pts.first else { return p }
    p.move(to: CGPoint(x: f.0 * s.x, y: f.1 * s.y))
    for q in pts.dropFirst() { p.addLine(to: CGPoint(x: q.0 * s.x, y: q.1 * s.y)) }
    if close { p.closeSubpath() }; return p
}
private func seg(_ pts: [(CGFloat, CGFloat)], _ s: CGPoint) -> Path { poly(pts, s, close: false) }
private func roundRect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ s: CGPoint) -> Path {
    Path(roundedRect: CGRect(x: x * s.x, y: y * s.y, width: w * s.x, height: h * s.y),
         cornerRadius: 4 * s.x)
}
private func line(_ w: CGFloat, _ s: CGPoint) -> StrokeStyle { StrokeStyle(lineWidth: w * s.x, lineCap: .round, lineJoin: .round) }

// MARK: - Cheese avatar (cutout + eyes + accessory)
struct CheeseAvatar: View {
    var style: CheeseStyle
    var size: CGFloat = 200
    var look: EyeLook? = nil
    var rotation: Double = 0
    var showAccessory: Bool = true
    var gaze: CGSize? = nil          // live pupil tracking (e.g. gyroscope on Home)
    var body: some View {
        ZStack {
            Cutout(name: "cheese-\(style.variety.rawValue)", width: size, sticker: true, rotation: rotation)
            GooglyEyes(size: size * 0.185, gap: size * 0.055, look: look ?? style.eyes, gaze: gaze)
                .rotationEffect(.degrees(rotation))
                .offset(y: -size * 0.13)
            if showAccessory, style.accessory != .none {
                AccessoryView(kind: style.accessory, size: size)
                    .rotationEffect(.degrees(rotation))
                    .offset(y: accessoryOffset(style.accessory, size))
            }
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Sticker button (chunky, thunks on press)
struct StickerButton: ButtonStyle {
    var fill: Color = .crCheese
    var fg: Color = .crInk
    var big: Bool = false
    var block: Bool = false
    func makeBody(configuration: Configuration) -> some View {
        let p = configuration.isPressed
        let dx: CGFloat = big ? 7 : 5, dy: CGFloat = big ? 8 : 6, r: CGFloat = 34
        return configuration.label
            .font(CRFont.impact(big ? 26 : 19)).textCase(.uppercase)
            .foregroundStyle(fg)
            .padding(.vertical, big ? 18 : 14).padding(.horizontal, big ? 30 : 22)
            .frame(maxWidth: block ? .infinity : nil, minHeight: big ? 64 : 50)
            .background(
                RoundedRectangle(cornerRadius: r, style: .continuous).fill(fill)
                    .overlay(RoundedRectangle(cornerRadius: r, style: .continuous)
                        .strokeBorder(.crInk, lineWidth: big ? 4 : 3))
            )
            .background(
                RoundedRectangle(cornerRadius: r, style: .continuous).fill(.crInk)
                    .offset(x: p ? 0 : dx, y: p ? 0 : dy)
            )
            .offset(x: p ? dx : 0, y: p ? dy : 0)
            .animation(.easeOut(duration: 0.07), value: p)
    }
}

// MARK: - Stamp (typewriter word in a wobbly box)
struct Stamp: View {
    var text: String
    var color: Color = .crHot
    var fontSize: CGFloat = 13
    var rotation: Double = 0
    var bg: Color? = nil
    var body: some View {
        Text(text.uppercased())
            .font(CRFont.type(fontSize)).tracking(fontSize > 24 ? 1 : 1.4)
            .foregroundStyle(color)
            .padding(.vertical, max(5, fontSize * 0.32)).padding(.horizontal, max(9, fontSize * 0.55))
            .background(RoundedRectangle(cornerRadius: 5).fill(bg ?? .clear))
            .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(color, lineWidth: max(2.5, fontSize * 0.11)))
            .rotationEffect(.degrees(rotation))
    }
}

// MARK: - Card + tape
struct CRCard<Content: View>: View {
    var fill: Color = .crBone
    var rotation: Double = 0
    @ViewBuilder var content: Content
    var body: some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 13, style: .continuous).fill(fill)
                    .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).strokeBorder(.crInk, lineWidth: 2.5))
                    .shadow(color: .black.opacity(0.3), radius: 0, x: 3, y: 4)
            )
            .rotationEffect(.degrees(rotation))
    }
}

struct Tape: View {
    var width: CGFloat = 74
    var rotation: Double = -7
    var body: some View {
        Rectangle().fill(Color(crRGB: 0xFFE796).opacity(0.62))
            .frame(width: width, height: 22)
            .blendMode(.multiply)
            .rotationEffect(.degrees(rotation))
            .shadow(color: .black.opacity(0.12), radius: 1, y: 1)
    }
}

// MARK: - Meter (thick ink bar, cheese fill)
struct CRMeter: View {
    var value: Double   // 0…1
    var height: CGFloat = 22
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: height).fill(.crBone)
                RoundedRectangle(cornerRadius: max(0, height - 6))
                    .fill(LinearGradient(colors: [.crCheese, .crCheeseDeep], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: max(0, (geo.size.width - 6) * min(1, max(0, value))))
                    .padding(3)
            }
            .overlay(RoundedRectangle(cornerRadius: height).strokeBorder(.crInk, lineWidth: 3))
        }
        .frame(height: height)
    }
}

// MARK: - Marker scribbles
enum Doodle { case star, spark, arrow, swirl, zoom, bang, loop }
struct Scribble: View {
    var kind: Doodle
    var color: Color = .crInk
    var size: CGFloat = 36
    var lineWidth: CGFloat = 3
    var rotation: Double = 0
    var body: some View {
        Canvas { ctx, sz in
            let s = sz.width / 40
            func P(_ pts: [(CGFloat, CGFloat)], close: Bool = false) -> Path {
                var p = Path(); guard let f = pts.first else { return p }
                p.move(to: CGPoint(x: f.0 * s, y: f.1 * s))
                for q in pts.dropFirst() { p.addLine(to: CGPoint(x: q.0 * s, y: q.1 * s)) }
                if close { p.closeSubpath() }; return p
            }
            let st = StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)
            switch kind {
            case .star:
                ctx.fill(P([(20,3),(24,16),(37,17),(26,25),(30,38),(20,30),(10,38),(14,25),(3,17),(16,16)], close: true), with: .color(color))
            case .spark:
                ctx.stroke(P([(20,4),(20,36)]), with: .color(color), style: st)
                ctx.stroke(P([(4,20),(36,20)]), with: .color(color), style: st)
                ctx.stroke(P([(9,9),(31,31)]), with: .color(color), style: StrokeStyle(lineWidth: lineWidth * 0.7, lineCap: .round))
                ctx.stroke(P([(31,9),(9,31)]), with: .color(color), style: StrokeStyle(lineWidth: lineWidth * 0.7, lineCap: .round))
            case .arrow:
                var a = Path(); a.move(to: CGPoint(x: 4 * s, y: 20 * s))
                a.addQuadCurve(to: CGPoint(x: 35 * s, y: 18 * s), control: CGPoint(x: 20 * s, y: 6 * s))
                ctx.stroke(a, with: .color(color), style: st)
                ctx.stroke(P([(28,14),(36,18),(33,27)]), with: .color(color), style: st)
            case .zoom:
                ctx.stroke(P([(4,10),(30,10)]), with: .color(color), style: st)
                ctx.stroke(P([(4,20),(36,20)]), with: .color(color), style: st)
                ctx.stroke(P([(4,30),(28,30)]), with: .color(color), style: st)
            case .bang:
                ctx.fill(P([(20,4),(18,24),(22,24)], close: true), with: .color(color))
                ctx.fill(Path(ellipseIn: CGRect(x: 17.4 * s, y: 30.4 * s, width: 5.2 * s, height: 5.2 * s)), with: .color(color))
            case .swirl:
                var sw = Path()
                sw.addArc(center: CGPoint(x: 20 * s, y: 20 * s), radius: 11 * s, startAngle: .degrees(0), endAngle: .degrees(310), clockwise: false)
                ctx.stroke(sw, with: .color(color), style: st)
            case .loop:
                var lp = Path(); lp.move(to: CGPoint(x: 5 * s, y: 25 * s))
                lp.addCurve(to: CGPoint(x: 35 * s, y: 25 * s), control1: CGPoint(x: 5 * s, y: 9 * s), control2: CGPoint(x: 35 * s, y: 9 * s))
                lp.addCurve(to: CGPoint(x: 24 * s, y: 22 * s), control1: CGPoint(x: 35 * s, y: 34 * s), control2: CGPoint(x: 22 * s, y: 33 * s))
                ctx.stroke(lp, with: .color(color), style: st)
            }
        }
        .frame(width: size, height: size)
        .rotationEffect(.degrees(rotation))
    }
}

// MARK: - Ransom title (per-letter font/colour/box, single line, marker-forward — matches hi-fi)
struct RansomText: View {
    var text: String
    var size: CGFloat = 36
    var body: some View {
        HStack(spacing: 2) {
            ForEach(Array(text.enumerated()), id: \.offset) { i, ch in
                if ch == " " {
                    Color.clear.frame(width: size * 0.26, height: 1)
                } else {
                    letter(String(ch), seed: hash(text, i))
                }
            }
        }
    }
    private func letter(_ ch: String, seed: Int) -> some View {
        // Bias to the bundled crayon marker so the title reads like the hi-fi ransom note.
        let fonts: [Font] = [CRFont.display(size), CRFont.display(size * 0.94), CRFont.impact(size), CRFont.scratch(size)]
        let bgs: [Color] = [.crCheese, .crPink, .crCyan, .crBone, .crAcid, .crHot, .crBlue]
        let idx = seed % bgs.count
        let fg: Color = (idx == 5 || idx == 6) ? .white : .crInk
        let rot = Double((seed % 13) - 6) * 0.9
        return Text(ch.uppercased())
            .font(fonts[seed % fonts.count]).foregroundStyle(fg)
            .padding(.horizontal, size * 0.09).padding(.vertical, size * 0.02)
            .background(RoundedRectangle(cornerRadius: 5).fill(bgs[idx]))
            .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(.crInk, lineWidth: 2))
            .rotationEffect(.degrees(rot))
    }
    private func hash(_ s: String, _ i: Int) -> Int {
        var h = 7
        for c in s.unicodeScalars { h = (h * 31 + Int(c.value) + i * 13) % 9973 }
        return abs(h)
    }
}

// MARK: - Helpers
func crTime(_ t: Double) -> String { String(format: "%.1fs", t) }
