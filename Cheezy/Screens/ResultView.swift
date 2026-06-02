//
//  ResultView.swift
//  Cheezy — Result (the verdict: escaped! / splat!).
//

import SwiftUI

struct ResultView: View {
    let record: RunRecord
    @Binding var path: [Route]
    @Environment(GameStore.self) private var store
    @State private var pop = false
    @State private var toast: String? = nil

    private var escaped: Bool { record.outcome == .escaped }
    private var isBest: Bool { store.best?.id == record.id }

    var body: some View {
        WeirdScreen {
            RadialGradient(colors: escaped ? [.crAcid, .crGrass] : [.crHot, .crPurple],
                           center: .init(x: 0.5, y: 0.25), startRadius: 10, endRadius: 640)
        } content: {
            VStack(spacing: 0) {
                Text("THE VERDICT").font(CRFont.type(11)).foregroundStyle(.white).padding(.top, 60)

                Stamp(text: record.outcome.shout, color: escaped ? .crBlue : .crHot,
                      fontSize: 56, rotation: escaped ? -4 : 3, bg: .crBone)
                    .scaleEffect(pop ? 1 : 0.4)
                    .padding(.top, 12)

                ZStack {
                    CheeseAvatar(style: record.style, size: 108, look: escaped ? .up : .down,
                                 rotation: escaped ? -6 : 10)
                    Cutout(name: escaped ? "run-woman-pink" : "fall-man-blue", width: 68,
                           sticker: true, rotation: escaped ? -8 : 14)
                        .offset(x: 64, y: 18)
                }
                .padding(.vertical, 10)

                ticket
                    .padding(.horizontal, 22)

                Spacer()

                VStack(spacing: 10) {
                    Button { path = [.roll] } label: {
                        HStack(spacing: 8) { Text("roll again!"); Scribble(kind: .swirl, color: .crInk, size: 22) }
                    }
                    .buttonStyle(StickerButton(fill: .crCheese, big: true, block: true))
                    HStack(spacing: 10) {
                        Button { share() } label: { Text("share") }
                            .buttonStyle(StickerButton(fill: .crBone, block: true))
                        Button { path = [] } label: { Text("the hill") }
                            .buttonStyle(StickerButton(fill: .crBone, block: true))
                    }
                }
                .padding(.horizontal, 22).padding(.bottom, 28)
            }
            .overlay(alignment: .bottom) {
                if let t = toast {
                    Text(t.uppercased()).font(CRFont.impact(14)).foregroundStyle(.crInk)
                        .padding(.vertical, 10).padding(.horizontal, 16)
                        .background(Capsule().fill(.crCheese).overlay(Capsule().strokeBorder(.crInk, lineWidth: 2)))
                        .padding(.bottom, 120)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .onAppear { withAnimation(.spring(response: 0.45, dampingFraction: 0.5)) { pop = true } }
    }

    private var ticket: some View {
        CRCard(rotation: -1) {
            VStack(spacing: 0) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(record.style.name.isEmpty ? "your cheese" : record.style.name)
                            .font(CRFont.impact(18)).foregroundStyle(.crInk)
                        Text("\(record.style.region.isEmpty ? "the hill" : record.style.region) · today")
                            .font(CRFont.type(10)).foregroundStyle(.crInkSoft)
                    }
                    Spacer()
                    if isBest { Stamp(text: "new pb!", color: .crHot, fontSize: 12, rotation: -4) }
                }
                Rectangle().fill(.crInk.opacity(0.25)).frame(height: 2)
                    .overlay(Rectangle().stroke(style: StrokeStyle(lineWidth: 2, dash: [4, 4])).foregroundStyle(.crInk))
                    .padding(.vertical, 12)
                HStack(spacing: 0) {
                    stat("distance", "\(record.distance)", "m")
                    stat("time", crTime(record.time), "")
                }
                HStack(spacing: 0) {
                    stat("top speed", "\(record.topSpeed)", "km/h")
                    stat("grass eaten", "\(record.grass)", "%")
                }
                .padding(.top, 12)
            }
            .padding(18)
        }
    }

    private func stat(_ k: String, _ v: String, _ u: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(k.uppercased()).font(CRFont.type(9)).foregroundStyle(.crInkSoft)
            HStack(alignment: .firstTextBaseline, spacing: 1) {
                Text(v).font(CRFont.score(24)).foregroundStyle(.crInk)
                if !u.isEmpty { Text(u).font(CRFont.score(11)).foregroundStyle(.crInkSoft) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // Render the badge (cheese + info) and save it to the photo gallery (feedback #12 / #16).
    private func share() {
        let renderer = ImageRenderer(content: ShareCard(record: record))
        renderer.scale = 3
        guard let image = renderer.uiImage else { showToast("couldn't make the badge 😬"); return }
        PhotoSaver.save(image) { ok in
            Haptics.success()
            showToast(ok ? "badge saved to your gallery!" : "allow photo access to save 📷")
        }
    }

    private func showToast(_ message: String) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { toast = message }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.9) {
            withAnimation(.easeOut(duration: 0.3)) { toast = nil }
        }
    }
}
