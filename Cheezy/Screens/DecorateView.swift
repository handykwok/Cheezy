//
//  DecorateView.swift
//  Cheezy — Decorate your cheese (variety · eyes · hat · name). Step 2.
//  (Replaces the old Wrap studio — design-file-2 customises the cheese itself, not a wrapper.)
//

import SwiftUI

struct DecorateView: View {
    @Environment(GameStore.self) private var store
    @Binding var path: [Route]
    @State private var panel: Panel = .cheese

    enum Panel: String, CaseIterable { case cheese, eyes, hat, name }

    var body: some View {
        WeirdScreen {
            store.cheese.style.aura.color
        } content: {
            VStack(spacing: 0) {
                HStack { BackStamp { path.removeLast() }; Spacer() }
                    .padding(.horizontal, 16).padding(.top, 8)

                Text("STEP 1 / PIMP YOUR CHEESE").font(CRFont.type(11)).foregroundStyle(.crInk)
                    .padding(.top, 4)

                CheeseAvatar(style: store.cheese.style, size: 200, look: store.cheese.style.eyes, rotation: -3)
                    .frame(height: 226)

                // sheet
                VStack(spacing: 12) {
                    // category tabs — kept on a single line (feedback #10)
                    HStack(spacing: 6) {
                        ForEach(Panel.allCases, id: \.self) { p in
                            Button { Haptics.select(); panel = p } label: {
                                Text(p.rawValue.uppercased())
                                    .font(CRFont.type(12)).lineLimit(1).minimumScaleFactor(0.7)
                                    .foregroundStyle(.crInk)
                                    .frame(maxWidth: .infinity, minHeight: 40)
                                    .background(RoundedRectangle(cornerRadius: 12).fill(panel == p ? Color.crCheese : .crBone))
                                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.crInk, lineWidth: panel == p ? 2.5 : 1.5))
                            }.buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16).padding(.top, 14)

                    ScrollView { panelBody.padding(.horizontal, 18).padding(.bottom, 16) }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous).fill(.crBone)
                        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(.crInk, lineWidth: 2.5))
                        .ignoresSafeArea(edges: .bottom)
                )

                // next: shake to size the cheese (feedback #13 — shake comes after decorate)
                Button { path.append(.make) } label: {
                    HStack(spacing: 10) { Text("shake it!"); Scribble(kind: .arrow, color: .white, size: 24) }
                }
                .buttonStyle(StickerButton(fill: .crHot, fg: .white, big: true, block: true))
                .padding(.horizontal, 18).padding(.vertical, 12)
            }
        }
    }

    // store is a reference type, so picks mutate store.cheese.style.* directly.
    @ViewBuilder
    private var panelBody: some View {
        switch panel {
        case .cheese:
            grid {
                ForEach(Variety.allCases, id: \.self) { v in
                    pick(on: store.cheese.style.variety == v) {
                        Haptics.select(); store.cheese.style.variety = v
                    } label: {
                        Cutout(name: "cheese-\(v.rawValue)", width: 64)
                        Text(v.rawValue).font(CRFont.type(10)).foregroundStyle(.crInk)
                    }
                }
            }
        case .eyes:
            grid {
                ForEach(EyeLook.allCases, id: \.self) { l in
                    pick(on: store.cheese.style.eyes == l) {
                        Haptics.select(); store.cheese.style.eyes = l
                    } label: {
                        GooglyEyes(size: 30, gap: 6, look: l, wob: false)
                        Text(l.rawValue).font(CRFont.type(10)).foregroundStyle(.crInk).padding(.top, 4)
                    }
                }
            }
        case .hat:
            grid {
                ForEach(Accessory.allCases, id: \.self) { a in
                    pick(on: store.cheese.style.accessory == a) {
                        Haptics.select(); store.cheese.style.accessory = a
                    } label: {
                        ZStack {
                            if a == .none { Text("none").font(CRFont.type(12)).foregroundStyle(.crInkSoft) }
                            else { AccessoryView(kind: a, size: 96) }
                        }
                        .frame(width: 58, height: 42)
                        Text(a.rawValue).font(CRFont.type(10)).foregroundStyle(.crInk)
                    }
                }
            }
        case .name:
            VStack(alignment: .leading, spacing: 6) {
                Text("NAME YOUR CHEESE").font(CRFont.type(11)).foregroundStyle(.crInkSoft)
                weirdField(binding(\.name), "sir rolls-a-lot")
                Text("WHERE YOU FROM?").font(CRFont.type(11)).foregroundStyle(.crInkSoft).padding(.top, 14)
                weirdField(binding(\.region), "the hill, probably")
                Text("BACKGROUND VIBE").font(CRFont.type(11)).foregroundStyle(.crInkSoft).padding(.top, 16)
                HStack(spacing: 10) {
                    ForEach(Aura.allCases, id: \.self) { a in
                        Button { Haptics.select(); store.cheese.style.auraRaw = a.rawValue } label: {
                            Circle().fill(a.color).frame(width: 42, height: 42)
                                .overlay(Circle().strokeBorder(.crInk, lineWidth: store.cheese.style.aura == a ? 4 : 2.5))
                        }.buttonStyle(.plain)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func binding(_ key: WritableKeyPath<CheeseStyle, String>) -> Binding<String> {
        Binding(get: { store.cheese.style[keyPath: key] },
                set: { store.cheese.style[keyPath: key] = $0 })
    }

    private func grid<C: View>(@ViewBuilder _ content: () -> C) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 11), count: 3), spacing: 11) {
            content()
        }
        .padding(.top, 6)
    }

    private func pick<C: View>(on: Bool, _ action: @escaping () -> Void, @ViewBuilder label: () -> C) -> some View {
        Button(action: action) {
            VStack(spacing: 4) { label() }
                .frame(maxWidth: .infinity, minHeight: 92)
                .background(RoundedRectangle(cornerRadius: 12).fill(on ? Color.crCheese : .crBone))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.crInk, lineWidth: on ? 3 : 2))
        }
        .buttonStyle(.plain)
    }

    private func weirdField(_ text: Binding<String>, _ placeholder: String) -> some View {
        TextField(placeholder, text: text)
            .font(CRFont.body(18)).foregroundStyle(.crInk)
            .padding(.vertical, 11).padding(.horizontal, 14)
            .background(RoundedRectangle(cornerRadius: 10).fill(.crBone))
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(.crInk, lineWidth: 2.5))
    }
}
