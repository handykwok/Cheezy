//
//  HomeView.swift
//  Cheezy — Home / Start (direction A · diorama poster).
//

import SwiftUI

struct HomeView: View {
    @Environment(GameStore.self) private var store
    @Binding var path: [Route]
    @State private var bob = false

    var body: some View {
        CRScreen {
            // masthead
            VStack(alignment: .leading, spacing: 10) {
                Stamp(text: "★ Est. 1826 · Cooper's Hill ★", color: .crRed, rotation: -3, size: 10)
                Text("Cheese\nRoll")
                    .font(CRFont.display(58)).foregroundStyle(.crInk)
                    .rotationEffect(.degrees(-2)).fixedSize()
                Text("one wheel · one brutal hill")
                    .font(CRFont.type(12)).foregroundStyle(.crInkSoft)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(.leading, 26).padding(.top, 70)

            // best-record ticket (→ history)
            if let b = store.best {
                Button { path = [.history] } label: {
                    ZStack(alignment: .top) {
                        Tape(width: 46, rotation: -10).offset(x: -2, y: -8)
                        TornCard(rotation: 3) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("BEST RECORD").font(CRFont.type(8)).tracking(1).foregroundStyle(.crInkSoft)
                                Text("\(b.distance) m").font(CRFont.display(26)).foregroundStyle(.crInk)
                                DashedDivider().padding(.vertical, 2)
                                Text(crTime(b.time)).font(CRFont.type(10)).foregroundStyle(.crInkSoft)
                                Stamp(text: b.outcome.display, color: .crRed, rotation: -6, size: 8)
                            }
                            .padding(12).frame(width: 118, alignment: .leading)
                        }
                    }
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(.trailing, 18).padding(.top, 74)
            }

            // hero: spotlit idle cheese on grass (tap → make)
            VStack(spacing: 0) {
                Button { path = [.make] } label: {
                    CheeseView(size: 178, wrapped: false).rotationEffect(.degrees(bob ? 1.5 : -2))
                }
                .buttonStyle(.plain)
                GrassPatch(width: 280).offset(y: -22)
                CRNote(text: "tap the wheel to shape & wrap it").padding(.top, 6)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .offset(y: 24)

            // ROLL
            VStack(spacing: 12) {
                Button("ROLL!") { path = [.roll] }.buttonStyle(PrimaryButtonStyle())
                Text("tilt to steer · flick to fly").font(CRFont.type(11)).foregroundStyle(.crInkSoft)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .padding(.bottom, 86)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 3.4).repeatForever(autoreverses: true)) { bob = true }
        }
    }
}
