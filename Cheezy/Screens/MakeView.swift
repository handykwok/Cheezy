//
//  MakeView.swift
//  Cheezy — Make your cheese (shake to grow). Step 1.
//  Shake the phone, OR tap the SHAKE button (Simulator fallback). Harder = bigger.
//

import SwiftUI

struct MakeView: View {
    @Environment(GameStore.self) private var store
    @Binding var path: [Route]
    @State private var motion = MotionManager()
    @State private var grow: Double = 0
    @State private var done = false
    @State private var wob = false
    @State private var decayTimer: Timer?

    private var avatarSize: CGFloat { 104 + grow * 150 }
    private var tier: String {
        grow < 0.30 ? "a lil baby cheese"
        : grow < 0.62 ? "a respectable wheel"
        : grow < 0.88 ? "an ABSOLUTE UNIT" : "a cursed cheese boulder"
    }

    var body: some View {
        WeirdScreen {
            RadialGradient(colors: [.crPink, .crPurple], center: .init(x: 0.5, y: 0.3), startRadius: 10, endRadius: 620)
        } content: {
            VStack(spacing: 0) {
                HStack { BackStamp { path.removeLast() }; Spacer() }
                    .padding(.horizontal, 16).padding(.top, 8)

                Text("STEP 2 / SIZE YOUR CHEESE").font(CRFont.type(11)).foregroundStyle(.white.opacity(0.9))
                    .padding(.top, 6)
                Text(done ? "PERFECT." : "shake your phone!")
                    .font(CRFont.impact(30)).foregroundStyle(.white)
                    .padding(.top, 8)

                Spacer()
                ZStack {
                    CheeseAvatar(style: store.cheese.style, size: avatarSize,
                                 look: done ? .down : .mid, showAccessory: done)
                        .rotationEffect(.degrees(wob && !done ? 3 : -3))
                    if grow > 0.6 && !done {
                        Scribble(kind: .bang, color: .crCheese, size: 46)
                            .offset(x: avatarSize * 0.4, y: -avatarSize * 0.4)
                    }
                }
                .frame(height: 280)
                .animation(.spring(response: 0.25, dampingFraction: 0.6), value: grow)

                Spacer()

                VStack(spacing: 8) {
                    HStack {
                        Text("SIZE").font(CRFont.type(11)).foregroundStyle(.white)
                        Spacer()
                        Text("\(Int(grow * 100))%").font(CRFont.score(18)).foregroundStyle(.white)
                    }
                    CRMeter(value: grow)
                    Text(done ? "wrapped & ready!" : tier)
                        .font(CRFont.body(15)).bold().foregroundStyle(.white)
                        .frame(minHeight: 22)

                    if done {
                        Color.clear.frame(height: 116)
                    } else {
                        Button { bump(0.09) } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "iphone.radiowaves.left.and.right")
                                Text("shake!!")
                            }
                        }
                        .buttonStyle(StickerButton(fill: .crAcid, big: true, block: true))
                        .padding(.top, 2)

                        Button { finish() } label: { Text("that's enough →") }
                            .buttonStyle(StickerButton(fill: .crBone, block: true))
                            .opacity(grow < 0.08 ? 0.5 : 1)
                            .disabled(grow < 0.08)
                    }
                }
                .padding(.horizontal, 22).padding(.bottom, 28)
            }
        }
        .onAppear {
            Haptics.prepare(); motion.start()
            withAnimation(.easeInOut(duration: 0.12).repeatForever(autoreverses: true)) { wob = true }
            startDecay()
        }
        .onDisappear { motion.stop(); decayTimer?.invalidate() }
        .onChange(of: motion.shake) { _, s in
            if s > 0.15 && !done { bump(s * 0.06) }
        }
    }

    private func bump(_ amount: Double) {
        guard !done else { return }
        grow = min(1, grow + amount)
        Haptics.thump()           // stronger shake feedback (feedback #8)
        motion.shake = 0
    }

    // feedback #9 — stop shaking and the cheese shrinks back down.
    private func startDecay() {
        decayTimer?.invalidate()
        decayTimer = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { _ in
            if !done && grow > 0 { grow = max(0, grow - 0.011) }
        }
    }

    private func finish() {
        guard grow >= 0.08, !done else { return }
        done = true
        decayTimer?.invalidate()
        store.cheese.size = grow
        Haptics.success()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) { path.append(.roll) }
    }
}

/// Small weirdcore back control reused across pushed screens.
struct BackStamp: View {
    var action: () -> Void
    var body: some View {
        Button { Haptics.tick(); action() } label: {
            Stamp(text: "← back", color: .crInk, fontSize: 12, bg: .crBone)
        }.buttonStyle(.plain)
    }
}
