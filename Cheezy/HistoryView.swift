//
//  HistoryView.swift
//  Cheezy — Record History (direction A · scrapbook grid). Personal best on top.
//  Your album only — no leaderboards, no ranking.
//

import SwiftUI

struct HistoryView: View {
    @Environment(GameStore.self) private var store
    @Binding var path: [Route]

    private var sorted: [RunRecord] { store.runs.sorted { $0.distance > $1.distance } }
    private var best: RunRecord? { sorted.first }
    private var rest: [RunRecord] { store.runs.reversed().filter { $0.id != best?.id } }

    var body: some View {
        CRScreen {
            VStack(spacing: 0) {
                HStack { BackPill(label: "home") { path = [] }; Spacer() }
                    .padding(.horizontal, 18).padding(.top, 6)

                if store.runs.isEmpty {
                    Spacer()
                    VStack(spacing: 10) {
                        Image(systemName: "scroll").font(.system(size: 48)).foregroundStyle(.crInkFaint)
                        Text("No rolls yet").font(CRFont.display(24)).foregroundStyle(.crInkSoft)
                        Text("be the first cheese down the hill").font(CRFont.type(11)).foregroundStyle(.crInkFaint)
                    }
                    Spacer()
                    Button("Roll a cheese") { path = [.make] }.buttonStyle(PrimaryButtonStyle()).padding(.bottom, 40)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            HStack(alignment: .bottom, spacing: 8) {
                                Text("My Rolls").font(CRFont.display(32)).foregroundStyle(.crInk)
                                Stamp(text: "scrapbook", color: .crRed, rotation: -4, size: 9)
                            }

                            if let b = best {
                                ZStack(alignment: .topLeading) {
                                    TornCard {
                                        HStack(spacing: 16) {
                                            CheeseView(size: 64, wrapped: true, ribbon: .crRed)
                                            VStack(alignment: .leading, spacing: 3) {
                                                Text("\(b.distance) m").font(CRFont.display(38)).foregroundStyle(.crInk)
                                                Text("\(crTime(b.time)) · \(b.outcome.rawValue.lowercased()) · \(rel(b.date))")
                                                    .font(CRFont.type(11)).foregroundStyle(.crInkSoft)
                                            }
                                            Spacer()
                                        }.padding(16)
                                    }
                                    Text("★ BEST ★").font(CRFont.type(10)).foregroundStyle(.crInk)
                                        .padding(.vertical, 2).padding(.horizontal, 10)
                                        .background(Color.crCheese)
                                        .overlay(Rectangle().stroke(Color.crInk, lineWidth: 2))
                                        .rotationEffect(.degrees(-3)).offset(x: 14, y: -8)
                                }
                            }

                            LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                                ForEach(Array(rest.enumerated()), id: \.element.id) { i, r in
                                    TornCard(rotation: i % 2 == 0 ? -1.6 : 1.6) {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("\(r.distance) m").font(CRFont.display(24)).foregroundStyle(.crInk)
                                            Text(r.outcome.rawValue).font(CRFont.type(9)).foregroundStyle(.crInkSoft)
                                            DashedDivider()
                                            Text("\(crTime(r.time)) · \(rel(r.date))").font(CRFont.type(10)).foregroundStyle(.crInkSoft)
                                        }
                                        .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                }
                            }

                            VStack(spacing: 10) {
                                CRNote(text: "your album only — no leaderboards, no ranking")
                                Button("Roll again") { path = [.make] }.buttonStyle(PrimaryButtonStyle())
                            }
                            .frame(maxWidth: .infinity).padding(.top, 8).padding(.bottom, 30)
                        }
                        .padding(20)
                    }
                }
            }
        }
    }

    private func rel(_ d: Date) -> String {
        let f = RelativeDateTimeFormatter(); f.unitsStyle = .short
        return f.localizedString(for: d, relativeTo: Date())
    }
}
