//
//  MakeView.swift
//  Cheezy — Make Your Cheese (shake meter). Step 1 of 2.
//  Shake the phone, OR hold the SHAKE stamp (Simulator fallback). Harder = bigger.
//

import SwiftUI

struct MakeView: View {
    @Environment(GameStore.self) private var store
    @Binding var path: [Route]
    @State private var motion = MotionManager()
    @State private var grow: Double = 0
    @State private var holdTimer: Timer?

    private var wheelSize: CGFloat { 96 + grow * 120 }
    private var full: Bool { grow >= 0.999 }
    private var sizeLabel: String {
        grow < 0.34 ? "a humble truckle" : grow < 0.7 ? "a proper wheel" : "a monster Gloucester"
    }

    var body: some View {
        CRScreen {
            VStack(spacing: 0) {
                HStack { BackPill(label: "back") { path.removeLast() }; Spacer() }
                    .padding(.horizontal, 18).padding(.top, 6)

                Stamp(text: "Step 1 of 2", rotation: -2, size: 9).padding(.top, 6)
                Text("Shake to form\nyour Gloucester")
                    .font(CRFont.display(34)).multilineTextAlignment(.center)
                    .foregroundStyle(.crInk).padding(.top, 8)

                Spacer()
                HStack(alignment: .center, spacing: 10) {
                    CRNote(text: "accelerometer\nreads every\nshake ↯").frame(width: 92)
                    CheeseView(size: wheelSize, wrapped: false)
                        .frame(width: 220, height: 220)
                        .animation(.spring(duration: 0.25), value: grow)
                        .onTapGesture { grow = min(1, grow + 0.12) }   // Simulator fallback
                    // meter
                    ZStack(alignment: .bottom) {
                        RoundedRectangle(cornerRadius: 12).stroke(Color.crInk, lineWidth: 2.5)
                        RoundedRectangle(cornerRadius: 9).fill(Color.crCheese)
                            .frame(height: max(0, 206 * grow)).padding(2)
                    }
                    .frame(width: 26, height: 210)
                }
                .frame(height: 240)

                Text(sizeLabel).font(CRFont.display(20)).foregroundStyle(.crInk).padding(.top, 14)
                Spacer()

                if full {
                    VStack(spacing: 8) {
                        Button("Wrap it up →") { store.cheese.size = grow; path.append(.wrap) }
                            .buttonStyle(PrimaryButtonStyle())
                        Text("locked in — onward to the studio").font(CRFont.type(11)).foregroundStyle(.crInkSoft)
                    }.padding(.bottom, 30)
                } else {
                    VStack(spacing: 8) {
                        ShakeStamp(onHold: startHold, onRelease: stopHold)
                        Text("shake your phone, or hold the stamp").font(CRFont.type(11)).foregroundStyle(.crInkSoft)
                    }.padding(.bottom, 30)
                }
            }
            .onAppear { motion.start() }
            .onDisappear { motion.stop(); stopHold() }
            .onChange(of: motion.shake) { _, s in
                if s > 0.15 { grow = min(1, grow + s * 0.05); motion.shake = 0 }
            }
        }
    }

    private func startHold() {
        stopHold()
        holdTimer = Timer.scheduledTimer(withTimeInterval: 0.055, repeats: true) { _ in
            grow = min(1, grow + 0.035)
        }
    }
    private func stopHold() { holdTimer?.invalidate(); holdTimer = nil }
}

/// Press-and-hold "SHAKE!" stamp button.
private struct ShakeStamp: View {
    var onHold: () -> Void
    var onRelease: () -> Void
    @GestureState private var pressed = false

    var body: some View {
        Text("SHAKE! ↯")
            .font(CRFont.display(24)).foregroundStyle(.crInk)
            .padding(.vertical, 15).padding(.horizontal, 40)
            .background(
                RoundedRectangle(cornerRadius: 26, style: .continuous).fill(Color.crCheese)
                    .shadow(color: .crCheeseLo, radius: 0, y: pressed ? 1 : 5)
                    .shadow(color: .black.opacity(0.18), radius: 8, y: 6)
            )
            .offset(y: pressed ? 4 : 0)
            .gesture(DragGesture(minimumDistance: 0).updating($pressed) { _, s, _ in s = true })
            .onChange(of: pressed) { _, p in p ? onHold() : onRelease() }
    }
}
