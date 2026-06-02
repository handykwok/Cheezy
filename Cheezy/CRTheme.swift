//
//  CRTheme.swift
//  Cheezy — paper-craft design system (from Claude Design hi-fi: craft.css)
//
//  NOTE on fonts: the design uses Rye (display), Special Elite (type), Nunito (body).
//  Those aren't system fonts. This file approximates them with serif / monospaced /
//  rounded system fonts so the project compiles with no extra setup. To match exactly,
//  add the .ttf files + UIAppFonts to Info.plist and switch CRFont to Font.custom(...).
//

import SwiftUI

// MARK: - Color tokens (auto light / dark, from craft.css)
// Defined on ShapeStyle so `.crInk` resolves inside .foregroundStyle / .fill / .stroke /
// .background, and is still reachable as `Color.crInk` in plain Color contexts.
extension ShapeStyle where Self == Color {
    static var crCream: Color { crDyn(0xE9DFC9, 0x221D16) }
    static var crCream2: Color { crDyn(0xE0D4BA, 0x1A1610) }
    static var crCard: Color { crDyn(0xF1E9D8, 0x2C261D) }
    static var crInk: Color { crDyn(0x2C271E, 0xECDFC4) }
    static var crInkSoft: Color { crDyn(0x6F6553, 0xB3A585) }
    static var crInkFaint: Color { crDyn(0xA99D84, 0x6F6450) }
    static var crCheese: Color { crDyn(0xE6B53D, 0xE8B948) }
    static var crCheeseLo: Color { crDyn(0xD9A531, 0xCAA033) }
    static var crCheeseRind: Color { crDyn(0xCAA64A, 0xB8923C) }
    static var crRed: Color { crDyn(0xAC3527, 0xCF6A5B) }
    static var crGrass: Color { crDyn(0x7EA23C, 0x7C9A44) }
    static var crGrassLo: Color { crDyn(0x5F7E2B, 0x5C7A30) }
    static var crBlue: Color { crDyn(0x39557A, 0x6F8AAC) }
}

extension Color {
    init(hex: String) {
        var h = hex; if h.hasPrefix("#") { h.removeFirst() }
        var v: UInt64 = 0; Scanner(string: h).scanHexInt64(&v)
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

// MARK: - Fonts (system approximations — see note above)
enum CRFont {
    static func display(_ s: CGFloat) -> Font { .system(size: s, weight: .black, design: .serif) }
    static func type(_ s: CGFloat) -> Font { .system(size: s, weight: .regular, design: .monospaced) }
    static func body(_ s: CGFloat) -> Font { .system(size: s, weight: .semibold, design: .rounded) }
}

// MARK: - Screen shell
struct PaperBackground: View {
    var body: some View {
        RadialGradient(colors: [.crCream, .crCream2], center: .top, startRadius: 0, endRadius: 760)
            .ignoresSafeArea()
    }
}

struct CRScreen<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        ZStack { PaperBackground(); content }
            .navigationBarBackButtonHidden(true)
            .toolbar(.hidden, for: .navigationBar)
    }
}

// MARK: - Paper components
struct TornCard<Content: View>: View {
    var rotation: Double = 0
    @ViewBuilder var content: Content
    var body: some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.crCard)
                    .shadow(color: .black.opacity(0.18), radius: 10, x: 0, y: 6)
            )
            .rotationEffect(.degrees(rotation))
    }
}

struct Tape: View {
    var width: CGFloat = 64
    var rotation: Double = -4
    var body: some View {
        LinearGradient(colors: [Color(white: 0.86).opacity(0.72), Color(white: 0.78).opacity(0.6)],
                       startPoint: .top, endPoint: .bottom)
            .frame(width: width, height: 22)
            .rotationEffect(.degrees(rotation))
            .shadow(color: .black.opacity(0.12), radius: 2, y: 1)
    }
}

struct Stamp: View {
    var text: String
    var color: Color = .crInk
    var rotation: Double = -2
    var size: CGFloat = 10
    var body: some View {
        Text(text.uppercased())
            .font(CRFont.type(size)).tracking(1)
            .foregroundStyle(color)
            .padding(.vertical, 5).padding(.horizontal, 11)
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(color, lineWidth: 2.4))
            .rotationEffect(.degrees(rotation))
    }
}

struct CRNote: View {
    var text: String
    var body: some View {
        Text(text).font(CRFont.type(12)).foregroundStyle(.crInkSoft)
            .multilineTextAlignment(.center).lineSpacing(3)
    }
}

struct BackPill: View {
    var label: String = "back"
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 3) { Image(systemName: "chevron.left"); Text(label) }
                .font(CRFont.type(13)).foregroundStyle(.crInk)
                .padding(.vertical, 8).padding(.horizontal, 14)
                .background(Capsule().fill(Color.crCard).shadow(color: .black.opacity(0.12), radius: 3, y: 1))
        }
    }
}

struct DashedDivider: View {
    var body: some View {
        CRLine().stroke(Color.crInkFaint, style: StrokeStyle(lineWidth: 1.5, dash: [4, 4])).frame(height: 1)
    }
}
struct CRLine: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path(); p.move(to: CGPoint(x: 0, y: 0)); p.addLine(to: CGPoint(x: r.width, y: 0)); return p
    }
}

// MARK: - Buttons
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(CRFont.display(22)).foregroundStyle(.crInk)
            .padding(.vertical, 16).padding(.horizontal, 30)
            .frame(minWidth: 210)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.crCheese)
                    .shadow(color: Color.crCheeseLo, radius: 0, x: 0, y: configuration.isPressed ? 1 : 5)
                    .shadow(color: .black.opacity(0.18), radius: 8, y: 6)
            )
            .offset(y: configuration.isPressed ? 4 : 0)
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
    }
}

struct GhostButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(CRFont.type(15)).foregroundStyle(.crInk)
            .padding(.vertical, 11).padding(.horizontal, 20)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.crInk, lineWidth: 2.4))
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

// MARK: - Cheese character
struct CheeseView: View {
    var size: CGFloat = 100
    var wrapped: Bool = false
    var ribbon: Color = .crRed
    var body: some View {
        ZStack {
            Circle().fill(RadialGradient(colors: [.crCheese, .crCheeseLo],
                                         center: .topLeading, startRadius: 4, endRadius: size))
            Circle().strokeBorder(Color.crCheeseRind, lineWidth: max(3, size * 0.05))
            ForEach(holes, id: \.self) { p in
                Circle().fill(Color.crCheeseLo.opacity(0.65))
                    .frame(width: size * 0.09, height: size * 0.09)
                    .offset(x: p.x * size, y: p.y * size)
            }
            if wrapped {
                // butcher-paper band + ribbon + knot (from craft.jsx Cheese)
                Rectangle().fill(Color.crCard.opacity(0.92)).frame(width: size * 0.40, height: size)
                Rectangle().fill(ribbon).frame(width: size * 0.085, height: size)
                RoundedRectangle(cornerRadius: size * 0.05, style: .continuous).fill(ribbon)
                    .frame(width: size * 0.17, height: size * 0.17)
                    .rotationEffect(.degrees(45))
            } else {
                HStack(spacing: size * 0.18) {
                    Capsule().fill(Color.crInk).frame(width: size * 0.05, height: size * 0.10)
                    Capsule().fill(Color.crInk).frame(width: size * 0.05, height: size * 0.10)
                }.offset(y: -size * 0.05)
                Smile().stroke(Color.crInk, style: StrokeStyle(lineWidth: size * 0.045, lineCap: .round))
                    .frame(width: size * 0.34, height: size * 0.18).offset(y: size * 0.12)
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .shadow(color: .black.opacity(0.18), radius: size * 0.08, y: size * 0.04)
    }
    private var holes: [CGPoint] {
        [CGPoint(x: -0.22, y: -0.16), CGPoint(x: 0.20, y: 0.22),
         CGPoint(x: 0.26, y: -0.24), CGPoint(x: -0.16, y: 0.26)]
    }
}
struct Smile: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.minY))
        p.addQuadCurve(to: CGPoint(x: r.maxX, y: r.minY), control: CGPoint(x: r.midX, y: r.maxY * 1.7))
        return p
    }
}

struct GrassPatch: View {
    var width: CGFloat = 200
    var body: some View {
        ZStack {
            Ellipse().fill(Color.crGrass).frame(width: width, height: width * 0.22)
            HStack(spacing: width * 0.05) {
                ForEach(0..<6, id: \.self) { _ in
                    Capsule().fill(Color.crGrassLo).frame(width: 3, height: width * 0.11)
                }
            }.offset(y: -width * 0.07)
        }.frame(width: width, height: width * 0.3)
    }
}

// MARK: - Helpers
func crTime(_ t: Double) -> String { let m = Int(t) / 60, s = Int(t) % 60; return String(format: "%d:%02d", m, s) }
