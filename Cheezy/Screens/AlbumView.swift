//
//  AlbumView.swift
//  Cheezy — the scrapbook of past rolls (best on top, no ranking).
//  (Renamed from History; the "album" tab in the Dock.)
//

import SwiftUI

struct AlbumView: View {
    @Environment(GameStore.self) private var store
    @Binding var path: [Route]

    private var sorted: [RunRecord] { store.runs.sorted { $0.distance > $1.distance } }

    var body: some View {
        WeirdScreen {
            LinearGradient(colors: [.crCheese, Color(crRGB: 0xFFE08A)], startPoint: .top, endPoint: .bottom)
        } content: {
            // The persistent Dock is owned by ContentView (real tab bar) — not rendered here.
            if store.runs.isEmpty { empty } else { list }
        }
    }

    private var list: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("YOUR SCRAPBOOK").font(CRFont.type(11)).foregroundStyle(.crInk)
                RansomText(text: "past rolls", size: 32).rotationEffect(.degrees(-2))
                Text("every glorious tumble, kept forever.")
                    .font(CRFont.body(15)).italic().foregroundStyle(.crInk)
                    .padding(.bottom, 2)

                ForEach(Array(sorted.enumerated()), id: \.element.id) { i, r in
                    row(r, top: i == 0)
                }
            }
            .padding(.horizontal, 20).padding(.top, 60).padding(.bottom, 110)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func row(_ r: RunRecord, top: Bool) -> some View {
        CRCard(rotation: top ? -1.4 : 1.2) {
            HStack(spacing: 12) {
                ZStack(alignment: .topTrailing) {
                    CheeseAvatar(style: r.style, size: 60, look: r.style.eyes, rotation: top ? -4 : 3)
                    if top { Scribble(kind: .star, color: .crHot, size: 22).offset(x: 6, y: -8) }
                }
                .frame(width: 64, height: 64)

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 7) {
                        Text(r.style.name.isEmpty ? "your cheese" : r.style.name)
                            .font(CRFont.impact(16)).foregroundStyle(.crInk).lineLimit(1)
                        if top { Stamp(text: "pb", color: .crBlue, fontSize: 11, rotation: -4) }
                    }
                    Text("\(rel(r.date)) · \(r.style.region.isEmpty ? "the hill" : r.style.region)")
                        .font(CRFont.type(10)).foregroundStyle(.crInkSoft).lineLimit(1)
                    HStack(spacing: 12) {
                        HStack(spacing: 1) {
                            Text("\(r.distance)").font(CRFont.score(17)).foregroundStyle(.crInk)
                            Text("m").font(CRFont.score(10)).foregroundStyle(.crInk)
                        }
                        Text(crTime(r.time)).font(CRFont.score(16)).foregroundStyle(.crInkSoft)
                    }
                }
                Spacer(minLength: 0)
                Stamp(text: r.outcome.tag, color: r.outcome == .escaped ? .crInk : .crHot,
                      fontSize: 11, rotation: top ? -4 : 4)
            }
            .padding(14)
        }
    }

    private var empty: some View {
        VStack(spacing: 12) {
            Text("YOUR SCRAPBOOK").font(CRFont.type(11)).foregroundStyle(.crInk)
            RansomText(text: "past rolls", size: 30).rotationEffect(.degrees(-2))
            Scribble(kind: .loop, color: .crInk, size: 60)
            Text("no rolls yet!").font(CRFont.body(16)).italic().foregroundStyle(.crInk)
            Button { path = [.decorate] } label: { Text("roll a cheese") }
                .buttonStyle(StickerButton(fill: .crCheese, big: true))
                .padding(.top, 6)
        }
        .padding(.bottom, 80)
    }

    private func rel(_ d: Date) -> String {
        let f = RelativeDateTimeFormatter(); f.unitsStyle = .short
        return f.localizedString(for: d, relativeTo: Date())
    }
}
