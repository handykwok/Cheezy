//
//  ShareCard.swift
//  Cheezy — the shareable "badge": cheese + run info, rendered to an image and saved to
//  the photo gallery so it can be shared with friends (feedback #16 / #12).
//

import SwiftUI

struct ShareCard: View {
    let record: RunRecord
    private var escaped: Bool { record.outcome == .escaped }

    var body: some View {
        VStack(spacing: 12) {
            Text("CHEESE ROLL").font(CRFont.type(13)).foregroundStyle(.crInk)
            Stamp(text: record.outcome.shout, color: escaped ? .crBlue : .crHot, fontSize: 40, bg: .crBone)

            CheeseAvatar(style: record.style, size: 140, look: escaped ? .up : .down)
                .frame(height: 152)

            Text(record.style.name.isEmpty ? "your cheese" : record.style.name)
                .font(CRFont.impact(22)).foregroundStyle(.crInk)
            Text("\(record.style.region.isEmpty ? "the hill" : record.style.region) · cooper's hill")
                .font(CRFont.type(10)).foregroundStyle(.crInkSoft)

            HStack(spacing: 16) {
                stat("\(record.distance)m", "distance")
                stat(crTime(record.time), "time")
                stat("\(record.topSpeed)k/h", "top speed")
            }
            .padding(.top, 6)
        }
        .padding(30)
        .frame(width: 360, height: 480)
        .background(
            LinearGradient(colors: escaped ? [.crAcid, .crGrass] : [.crHot, .crPurple],
                           startPoint: .top, endPoint: .bottom)
        )
    }

    private func stat(_ v: String, _ k: String) -> some View {
        VStack(spacing: 2) {
            Text(v).font(CRFont.score(20)).foregroundStyle(.crInk)
            Text(k.uppercased()).font(CRFont.type(9)).foregroundStyle(.crInk)
        }
        .frame(maxWidth: .infinity)
    }
}
