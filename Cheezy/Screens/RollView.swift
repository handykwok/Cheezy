//
//  RollView.swift
//  Cheezy — The Roll (first-person descent, weirdcore skin).
//
//  Controls (Iteration-2): TILT only — horizontal tilt steers to dodge, vertical tilt changes
//  speed (forward = faster, back = slower). No on-screen flick / left / right buttons.
//  Simulator fallback: drag anywhere (horizontal = steer, vertical = speed).
//
//  Also here: collision cue (red flash + screen shake + BONK), a prominent life row, and the
//  scenery swaps every 500 m (feedback #15).
//

import SwiftUI

struct RollView: View {
    @Environment(GameStore.self) private var store
    @Binding var path: [Route]
    @State private var vm = RollViewModel()
    @State private var motion = MotionManager()

    @State private var intro = 3            // 3 · 2 · 1 · 0=go
    @State private var flash = 0.0          // collision red-flash opacity
    @State private var shakeX = 0.0         // screen-shake offset
    @State private var showBonk = false     // BONK scribble burst
    @State private var danger = false       // last-life pulse
    @State private var zoneBanner = false   // "new ground!" on scenery change
    @State private var bgJitter = 0.0       // shaking background at high (red) zones

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                // ground — palette swaps per 300 m zone, escalating toward red (feedback #11/#15).
                // At the red zones (2+) the whole background shakes.
                Group {
                    LinearGradient(colors: groundColors(vm.zone), startPoint: .top, endPoint: .bottom)
                        .id(vm.zone)
                        .transition(.opacity)
                        .animation(.easeInOut(duration: 0.8), value: vm.zone)
                    Cutout(name: "hill-slope", width: w * 1.3)
                        .position(x: w * 0.5, y: h * 0.30).opacity(0.9)
                    GroundLines().stroke(Color.crInk.opacity(0.12), lineWidth: 2)
                    PaperGrain().opacity(0.5)
                }
                .scaleEffect(vm.zone >= 2 ? 1.05 : 1)        // oversize so the shake never reveals edges
                .offset(x: vm.zone >= 2 ? (bgJitter * 6 - 3) : 0,
                        y: vm.zone >= 2 ? (bgJitter * 4 - 2) : 0)

                obstacleLayer(w: w, h: h).allowsHitTesting(false)
                player(w: w, h: h).allowsHitTesting(false)

                // last-life danger vignette (feedback #2)
                if vm.lives == 1 && intro <= 0 {
                    RoundedRectangle(cornerRadius: 0)
                        .stroke(Color.crHot, lineWidth: 16)
                        .blur(radius: 14)
                        .opacity(danger ? 0.85 : 0.25)
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                }
                Color.crHot.opacity(flash).ignoresSafeArea().allowsHitTesting(false)

                hud(w: w, h: h)
                if vm.zone > 0 && zoneBanner { zoneBannerView }
                if intro > 0 { introOverlay }
            }
            .offset(x: shakeX)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 8)
                    .onChanged { g in
                        guard intro <= 0 else { return }
                        vm.dragSteer = max(-1, min(1, Double((g.location.x / w - 0.5) * 2.6)))
                        vm.dragSpeed = max(-1, min(1, Double(-(g.location.y / h - 0.5) * 2.4)))
                    }
                    .onEnded { _ in vm.dragSteer = nil; vm.dragSpeed = nil }
            )
        }
        .ignoresSafeArea()
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            Haptics.prepare(); motion.start()
            runCountdown()
            withAnimation(.easeInOut(duration: 0.45).repeatForever(autoreverses: true)) { danger = true }
            withAnimation(.easeInOut(duration: 0.08).repeatForever(autoreverses: true)) { bgJitter = 1 }
        }
        .onChange(of: vm.hitToken) { _, n in if n > 0 { onCollision() } }
        .onChange(of: vm.zone) { _, z in if z > 0 { onZoneChange() } }
        .onChange(of: vm.finished) { _, done in
            if done {
                motion.stop()
                let r = vm.record(style: store.cheese.style)
                let best = store.finish(r)
                if r.outcome == .escaped || best { Haptics.success() } else { Haptics.warn() }
                path.append(.result(r))
            }
        }
        .onDisappear { motion.stop(); vm.stop() }
    }

    // calm → warming → red → deep-red danger as you descend deeper (feedback #11)
    private func groundColors(_ zone: Int) -> [Color] {
        switch min(zone, 3) {
        case 0:  return [.crCyan, Color(crRGB: 0xBFE6B0), .crGrass, .crGrassDeep]
        case 1:  return [.crPink, Color(crRGB: 0xE89A00), .crHot, .crGrassDeep]
        case 2:  return [.crHot, Color(crRGB: 0xE0571C), Color(crRGB: 0xC81A0E), .crPurple]
        default: return [.crHot, Color(crRGB: 0xA01405), .crHot, .crInk]
        }
    }

    // MARK: layers
    private func obstacleLayer(w: CGFloat, h: CGFloat) -> some View {
        ForEach(vm.obstacles) { ob in
            Group {
                if let img = ob.img { Cutout(name: img, width: 84) }
                else { Tuft(width: 64) }
            }
            .scaleEffect(0.18 + ob.z * 1.3)
            .position(x: obstacleX(ob, w), y: h * (0.36 + ob.z * 0.52))
            .opacity(ob.z < 0.04 ? 0 : 1)
        }
    }

    private func player(w: CGFloat, h: CGFloat) -> some View {
        ZStack {
            // the cutout spins; eyes + hat stay facing forward
            Cutout(name: "cheese-\(store.cheese.style.variety.rawValue)", width: 150, sticker: true)
                .rotationEffect(.degrees(vm.distance * 16))
            GooglyEyes(size: 150 * 0.185, gap: 150 * 0.055, look: .down).offset(y: -150 * 0.13)
            if store.cheese.style.accessory != .none {
                AccessoryView(kind: store.cheese.style.accessory, size: 150)
                    .offset(y: accessoryOffset(store.cheese.style.accessory, 150))
            }
            if showBonk {
                ZStack {
                    Scribble(kind: .bang, color: .crHot, size: 64, lineWidth: 5)
                    Stamp(text: "bonk!", color: .crHot, fontSize: 18, rotation: -8, bg: .crBone)
                        .offset(x: 60, y: -44)
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .position(x: w * (0.5 + vm.cheeseX * 0.40), y: h - 168)
    }

    private func hud(w: CGFloat, h: CGFloat) -> some View {
        VStack(spacing: 10) {
            HStack(alignment: .center) {
                Button { motion.stop(); vm.stop(); path.removeLast() } label: {
                    Stamp(text: "✕", color: .crInk, fontSize: 13, bg: .crBone)
                }.buttonStyle(.plain)
                Spacer()
                lifeRow
                Spacer()
                Color.clear.frame(width: 30, height: 1)
            }
            .padding(.top, 52).padding(.horizontal, 14)

            HStack(alignment: .top) {
                statCard("distance", "\(Int(vm.distance))", "m", rot: -3)
                Spacer()
                statCard("speed", "\(vm.speedKmh)", "k/h", rot: 3)
            }
            .padding(.horizontal, 12)
            Spacer()
            Text("tilt to steer · tilt forward to fly")
                .font(CRFont.type(10)).foregroundStyle(.crInk.opacity(0.6))
                .padding(.bottom, 36)
        }
    }

    private var lifeRow: some View {
        HStack(spacing: 8) {
            ForEach(0..<RollViewModel.startLives, id: \.self) { i in
                let alive = i < vm.lives
                ZStack {
                    Circle().fill(alive ? .crCheese : .crInk.opacity(0.12))
                        .overlay(Circle().strokeBorder(.crInk, lineWidth: 3))
                    if alive {
                        Image(systemName: "heart.fill").font(.system(size: 14, weight: .black)).foregroundStyle(.crHot)
                    } else {
                        Image(systemName: "xmark").font(.system(size: 13, weight: .black)).foregroundStyle(.crInk.opacity(0.5))
                    }
                }
                .frame(width: 34, height: 34)
                .scaleEffect(alive ? 1 : 0.82)
                .shadow(color: .black.opacity(0.3), radius: 0, x: 2, y: 3)
                .animation(.spring(response: 0.3, dampingFraction: 0.45), value: vm.lives)
            }
        }
        .padding(.horizontal, 10).padding(.vertical, 6)
        .background(Capsule().fill(.crBone).overlay(Capsule().strokeBorder(.crInk, lineWidth: 2.5)))
        .shadow(color: .black.opacity(0.3), radius: 0, x: 3, y: 4)
        .scaleEffect(vm.lives == 1 && danger ? 1.06 : 1)
    }

    // bigger, shadowless stat cards (feedback #11)
    private func statCard(_ label: String, _ value: String, _ unit: String, rot: Double) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(label.uppercased()).font(CRFont.type(10)).foregroundStyle(.crInkSoft)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value).font(CRFont.score(36)).foregroundStyle(.crInk)
                Text(unit).font(CRFont.score(14)).foregroundStyle(.crInkSoft)
            }
        }
        .padding(.vertical, 8).padding(.horizontal, 13)
        .background(
            RoundedRectangle(cornerRadius: 13, style: .continuous).fill(.crCream)
                .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).strokeBorder(.crInk, lineWidth: 2.5))
        )
        .rotationEffect(.degrees(rot))
    }

    private var zoneBannerView: some View {
        Stamp(text: "new ground!", color: .crHot, fontSize: 26, rotation: -3, bg: .crBone)
            .transition(.scale.combined(with: .opacity))
            .allowsHitTesting(false)
    }

    private var introOverlay: some View {
        ZStack {
            Color.crInk.opacity(0.18).ignoresSafeArea()
            Stamp(text: "\(intro)", color: .crHot, fontSize: 78, bg: .crBone)
                .id(intro)
                .transition(.scale.combined(with: .opacity))
        }
        .allowsHitTesting(false)
    }

    // MARK: actions
    private func runCountdown() {
        func step(_ n: Int, after: Double) {
            DispatchQueue.main.asyncAfter(deadline: .now() + after) {
                intro = n; Haptics.tick()
                if n <= 0 { vm.start(motion, size: store.cheese.size) }   // #14 size affects speed
            }
        }
        step(2, after: 0.6); step(1, after: 1.3); step(0, after: 2.0)
    }

    private func onCollision() {
        Haptics.bonk()
        flash = 0.55
        withAnimation(.easeOut(duration: 0.5)) { flash = 0 }
        withAnimation(.spring(response: 0.18, dampingFraction: 0.25)) { shakeX = 14 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.4)) { shakeX = 0 }
        }
        withAnimation(.spring(response: 0.2, dampingFraction: 0.5)) { showBonk = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
            withAnimation(.easeOut(duration: 0.2)) { showBonk = false }
        }
    }

    private func onZoneChange() {
        Haptics.success()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { zoneBanner = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
            withAnimation(.easeOut(duration: 0.3)) { zoneBanner = false }
        }
    }

    private func obstacleX(_ ob: RollViewModel.Obstacle, _ w: CGFloat) -> CGFloat {
        w * (0.5 + ob.lane * (0.08 + ob.z * 0.42))
    }
}

// scrolling-feel perspective lines
private struct GroundLines: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let vp = CGPoint(x: r.midX, y: r.height * 0.30)
        for fx in stride(from: -0.7, through: 1.7, by: 0.4) {
            p.move(to: vp); p.addLine(to: CGPoint(x: r.width * fx, y: r.maxY))
        }
        for fy in [0.48, 0.64, 0.82] {
            p.move(to: CGPoint(x: 0, y: r.height * fy)); p.addLine(to: CGPoint(x: r.width, y: r.height * fy))
        }
        return p
    }
}

// a little grass tuft obstacle
private struct Tuft: View {
    var width: CGFloat
    var body: some View {
        Canvas { ctx, size in
            let s = size.width / 60
            var p = Path()
            p.move(to: CGPoint(x: 6 * s, y: 44 * s))
            p.addCurve(to: CGPoint(x: 8 * s, y: 14 * s), control1: CGPoint(x: 4 * s, y: 30 * s), control2: CGPoint(x: 2 * s, y: 24 * s))
            p.addLine(to: CGPoint(x: 14 * s, y: 38 * s))
            p.addLine(to: CGPoint(x: 21 * s, y: 12 * s))
            p.addLine(to: CGPoint(x: 25 * s, y: 38 * s))
            p.addLine(to: CGPoint(x: 36 * s, y: 16 * s))
            p.addLine(to: CGPoint(x: 38 * s, y: 40 * s))
            p.addLine(to: CGPoint(x: 49 * s, y: 18 * s))
            p.addLine(to: CGPoint(x: 51 * s, y: 42 * s))
            p.closeSubpath()
            ctx.fill(p, with: .color(.crGrass))
            ctx.stroke(p, with: .color(.crInk), style: StrokeStyle(lineWidth: 2 * s, lineJoin: .round))
        }
        .frame(width: width, height: width * 0.73)
        .shadow(color: .black.opacity(0.3), radius: 0, x: 2, y: 3)
    }
}
