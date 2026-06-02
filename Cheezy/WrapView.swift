//
//  WrapView.swift
//  Cheezy — Cheese Wrap Studio (direction B · sticker collage). Step 2 of 2.
//  Decorate the wrap: tap a sticker to add, drag to place, double-tap to remove.
//  Pick paper pattern + ribbon colour, add your name + region.
//

import SwiftUI

struct WrapView: View {
    @Environment(GameStore.self) private var store
    @Binding var path: [Route]
    @State private var wrap = WrapStyle()

    private let stickers = ["★", "✿", "♥", "☘", "✦", "⚑", "✚", "❀"]
    private let patterns = ["plain", "stripe", "dot", "gingham"]
    private let ribbons  = ["AC3527", "39557A", "D9A531", "5F7E2B", "2C271E"]

    var body: some View {
        CRScreen {
            VStack(spacing: 12) {
                HStack { BackPill(label: "back") { path.removeLast() }; Spacer() }
                    .padding(.horizontal, 18).padding(.top, 6)

                VStack(spacing: 2) {
                    Text("Wrap Studio").font(CRFont.display(28)).foregroundStyle(.crInk)
                    Text("STEP 2 OF 2 · DECORATE").font(CRFont.type(10)).tracking(1).foregroundStyle(.crInkSoft)
                }

                // wrap canvas
                ZStack(alignment: .top) {
                    Tape(width: 70, rotation: -5).offset(y: -11).zIndex(2)
                    TornCard {
                        GeometryReader { geo in
                            ZStack {
                                WrapPattern(name: wrap.pattern)
                                CheeseView(size: 150, wrapped: true, ribbon: Color(hex: wrap.ribbonHex))
                                    .position(x: geo.size.width / 2, y: geo.size.height * 0.46)
                                ForEach(wrap.stickers) { s in
                                    Text(s.glyph)
                                        .font(.system(size: 26)).foregroundStyle(Color(hex: s.colorHex))
                                        .rotationEffect(.degrees(s.rot))
                                        .position(x: s.x * geo.size.width, y: s.y * geo.size.height)
                                        .gesture(
                                            DragGesture(coordinateSpace: .named("canvas"))
                                                .onChanged { g in move(s, to: g.location, in: geo.size) }
                                        )
                                        .onTapGesture(count: 2) { remove(s) }
                                }
                                if !wrap.name.isEmpty {
                                    VStack(spacing: 0) {
                                        Text(wrap.name).font(CRFont.display(22)).foregroundStyle(.crInk)
                                        if !wrap.region.isEmpty {
                                            Text("of \(wrap.region)").font(CRFont.type(10)).foregroundStyle(.crInkSoft)
                                        }
                                    }.position(x: geo.size.width / 2, y: geo.size.height - 26)
                                }
                            }
                            .coordinateSpace(name: "canvas")
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .frame(height: 268)
                    }
                }
                .padding(.horizontal, 20)

                // sticker drawer
                VStack(alignment: .leading, spacing: 6) {
                    Text("STICKER DRAWER · tap to add · drag · 2-tap removes")
                        .font(CRFont.type(9)).foregroundStyle(.crInkSoft)
                    HStack(spacing: 8) {
                        ForEach(Array(stickers.enumerated()), id: \.offset) { i, g in
                            Button { add(g) } label: {
                                Text(g).font(.system(size: 19)).foregroundStyle(.crInk)
                                    .frame(width: 38, height: 38)
                                    .background(RoundedRectangle(cornerRadius: 9).fill(i == 0 ? Color.crCheese : Color.crCard))
                                    .overlay(RoundedRectangle(cornerRadius: 9).stroke(Color.crInk, lineWidth: 2))
                            }.buttonStyle(.plain)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 16)

                // paper + ribbon
                HStack(alignment: .top, spacing: 20) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("PAPER").font(CRFont.type(9)).tracking(1).foregroundStyle(.crInkSoft)
                        HStack(spacing: 7) {
                            ForEach(patterns, id: \.self) { p in
                                WrapPattern(name: p).frame(width: 34, height: 34)
                                    .clipShape(RoundedRectangle(cornerRadius: 7))
                                    .overlay(RoundedRectangle(cornerRadius: 7)
                                        .stroke(Color.crInk, lineWidth: wrap.pattern == p ? 2.6 : 1.2))
                                    .onTapGesture { wrap.pattern = p }
                            }
                        }
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("RIBBON").font(CRFont.type(9)).tracking(1).foregroundStyle(.crInkSoft)
                        HStack(spacing: 7) {
                            ForEach(ribbons, id: \.self) { c in
                                Circle().fill(Color(hex: c)).frame(width: 28, height: 28)
                                    .overlay(Circle().stroke(Color.crInk, lineWidth: wrap.ribbonHex == c ? 3 : 1.5))
                                    .onTapGesture { wrap.ribbonHex = c }
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 16)

                // name + region
                HStack(spacing: 10) {
                    TextField("your name", text: $wrap.name).textFieldStyle(.roundedBorder)
                    TextField("home region", text: $wrap.region).textFieldStyle(.roundedBorder)
                }
                .font(CRFont.type(14)).padding(.horizontal, 16)

                Button("To the hill ▸") { store.cheese.wrap = wrap; path.append(.roll) }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.top, 2).padding(.bottom, 18)
            }
        }
    }

    private func add(_ g: String) {
        let c = ribbons[wrap.stickers.count % ribbons.count]
        wrap.stickers.append(Sticker(glyph: g,
                                     x: .random(in: 0.3...0.7), y: .random(in: 0.25...0.6),
                                     rot: .random(in: -15...15), colorHex: c))
    }
    private func move(_ s: Sticker, to loc: CGPoint, in size: CGSize) {
        guard let i = wrap.stickers.firstIndex(where: { $0.id == s.id }) else { return }
        wrap.stickers[i].x = min(0.94, max(0.04, loc.x / size.width))
        wrap.stickers[i].y = min(0.94, max(0.04, loc.y / size.height))
    }
    private func remove(_ s: Sticker) { wrap.stickers.removeAll { $0.id == s.id } }
}

/// Paper pattern background (plain / stripe / dot / gingham), drawn with Canvas.
struct WrapPattern: View {
    var name: String
    var body: some View {
        Canvas { ctx, size in
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(.crCard))
            switch name {
            case "stripe":
                var x = -size.height
                while x < size.width {
                    var p = Path(); p.move(to: CGPoint(x: x, y: 0)); p.addLine(to: CGPoint(x: x + size.height, y: size.height))
                    ctx.stroke(p, with: .color(.crRed.opacity(0.18)), lineWidth: 7)
                    x += 19
                }
            case "dot":
                var y = 8.0
                while y < size.height {
                    var x = 8.0
                    while x < size.width {
                        ctx.fill(Path(ellipseIn: CGRect(x: x - 2, y: y - 2, width: 4, height: 4)), with: .color(.crBlue.opacity(0.25)))
                        x += 18
                    }
                    y += 18
                }
            case "gingham":
                var i = 0.0
                while i < size.width { ctx.fill(Path(CGRect(x: i, y: 0, width: 6, height: size.height)), with: .color(.crGrass.opacity(0.14))); i += 22 }
                i = 0
                while i < size.height { ctx.fill(Path(CGRect(x: 0, y: i, width: size.width, height: 6)), with: .color(.crGrass.opacity(0.14))); i += 22 }
            default:
                break
            }
        }
    }
}
