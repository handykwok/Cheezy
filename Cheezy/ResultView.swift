//
//  ResultView.swift
//  Cheezy — Result (direction B · pressed ticket).
//

import SwiftUI

struct ResultView: View {
    let record: RunRecord
    @Binding var path: [Route]
    @Environment(GameStore.self) private var store

    private var escaped: Bool { record.outcome == .escaped }
    private var isBest: Bool { store.best?.id == record.id }
    private var runNo: Int { store.runs.count }

    var body: some View {
        CRScreen {
            VStack {
                HStack { BackPill(label: "home") { path = [] }; Spacer() }
                    .padding(.horizontal, 18).padding(.top, 6)

                Spacer()
                ZStack(alignment: .top) {
                    Tape(width: 76, rotation: -4).offset(y: -10).zIndex(2)
                    TornCard {
                        VStack(spacing: 12) {
                            Stamp(text: "Run ticket · #\(runNo)", rotation: -2, size: 9)
                            Stamp(text: record.outcome.display,
                                  color: escaped ? .crGrassLo : .crRed, rotation: -7, size: 30)
                                .padding(.vertical, 6)
                            Text(escaped ? "you outran the wheel down Cooper's Hill"
                                         : "face-planted gloriously near the bottom")
                                .font(CRFont.type(11)).foregroundStyle(.crInkSoft)
                                .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                            DashedDivider().padding(.vertical, 2)
                            HStack(spacing: 12) {
                                statBox("TIME", crTime(record.time))
                                statBox("DISTANCE", "\(record.distance) m")
                            }
                        }
                        .padding(22).frame(width: 250)
                    }
                    if isBest {
                        Text("NEW BEST!").font(CRFont.type(10)).foregroundStyle(.crInk)
                            .padding(.vertical, 4).padding(.horizontal, 11)
                            .background(Color.crCheese)
                            .overlay(Rectangle().stroke(Color.crInk, lineWidth: 2))
                            .rotationEffect(.degrees(6))
                            .offset(x: 96, y: 8).zIndex(3)
                    }
                }
                Spacer()

                VStack(spacing: 12) {
                    Button("Roll Again") { path = [.roll] }.buttonStyle(PrimaryButtonStyle())
                    HStack(spacing: 12) {
                        Button("My Rolls") { path = [.history] }.buttonStyle(GhostButtonStyle())
                        Button("Share ⤴") { }.buttonStyle(GhostButtonStyle())
                    }
                }
                .padding(.bottom, 30)
            }
        }
    }

    private func statBox(_ k: String, _ v: String) -> some View {
        VStack(spacing: 2) {
            Text(k).font(CRFont.type(8)).tracking(1).foregroundStyle(.crInkSoft)
            Text(v).font(CRFont.display(24)).foregroundStyle(.crInk)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 9)
        .overlay(RoundedRectangle(cornerRadius: 9).stroke(Color.crInk, lineWidth: 2.2))
    }
}
