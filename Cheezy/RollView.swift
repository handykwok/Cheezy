//
//  RollView.swift
//  Cheezy — The Roll (hybrid: first-person POV + side-on distance readout).
//  You ARE the cheese. Tilt to steer, flick to fly. Dodge what rushes up the hill.
//

import SwiftUI

struct RollView: View {
    @Environment(GameStore.self) private var store
    @Binding var path: [Route]
    @State private var vm = RollViewModel()
    @State private var motion = MotionManager()
    @State private var hints = true

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                // POV ground
                VStack(spacing: 0) {
                    LinearGradient(colors: [Color(hex: "D9C7A6"), Color(hex: "BFC58A")],
                                   startPoint: .top, endPoint: .bottom).frame(height: h * 0.36)
                    LinearGradient(colors: [.crGrass, .crGrassLo], startPoint: .top, endPoint: .bottom)
                }
                PerspectiveLines().stroke(Color.crInk.opacity(0.15), lineWidth: 2)

                // obstacles rushing up from the vanishing point
                ForEach(vm.obstacles) { ob in
                    ObstacleView(kind: ob.kind)
                        .scaleEffect(0.18 + ob.z * 1.25)
                        .position(x: obstacleX(ob, w), y: h * (0.36 + ob.z * 0.52))
                        .opacity(ob.z < 0.04 ? 0 : 1)
                }

                // player cheese (you), tumbling
                CheeseView(size: 92, wrapped: true, ribbon: Color(hex: store.cheese.wrap.ribbonHex))
                    .rotationEffect(.degrees(vm.distance * 9))
                    .position(x: w * (0.5 + vm.cheeseX * 0.40), y: h - 168)

                // HUD ribbon (side-on readout)
                VStack(spacing: 0) {
                    HStack {
                        Text("↘ \(Int(vm.distance)) m").font(CRFont.type(15)).foregroundStyle(.crInk)
                        Spacer()
                        Text(crTime(vm.time)).font(CRFont.type(15)).foregroundStyle(.crInk)
                    }
                    .padding(.horizontal, 20).frame(height: 38)
                    .background(Color.crCheese)
                    .overlay(Rectangle().fill(Color.crInk).frame(height: 3), alignment: .bottom)
                    Spacer()
                }
                .padding(.top, 52)

                // speed stamp
                VStack {
                    HStack {
                        Spacer()
                        TornCard(rotation: 5) {
                            VStack(spacing: 0) {
                                Text("\(vm.speedKmh)").font(CRFont.display(28)).foregroundStyle(.crRed)
                                Text("KM/H").font(CRFont.type(8)).foregroundStyle(.crInkSoft)
                            }.padding(8)
                        }.padding(.trailing, 14)
                    }
                    Spacer()
                }
                .padding(.top, 100)

                // quit + stumbles + hints
                VStack {
                    HStack {
                        BackPill(label: "quit") { motion.stop(); vm.stop(); path.removeLast() }
                        Spacer()
                        HStack(spacing: 4) {
                            ForEach(0..<3, id: \.self) { i in
                                Image(systemName: i < vm.stumbles ? "xmark.circle.fill" : "circle")
                                    .font(.system(size: 15)).foregroundStyle(.crInk)
                            }
                        }
                    }
                    .padding(.horizontal, 16).padding(.top, 94)
                    Spacer()
                    if hints {
                        HStack {
                            CRNote(text: "tilt to steer"); Spacer(); CRNote(text: "flick up to fly")
                        }.padding(.horizontal, 22).padding(.bottom, 96).transition(.opacity)
                    }
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { g in vm.dragSteer = max(-1, min(1, (g.location.x / w - 0.5) * 2.4)) }
                    .onEnded { _ in vm.dragSteer = nil }
            )
        }
        .ignoresSafeArea()
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            motion.start(); vm.start(motion)
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { withAnimation { hints = false } }
        }
        .onChange(of: vm.finished) { _, done in
            if done {
                motion.stop()
                let r = vm.record()
                store.finish(r)
                path.append(.result(r))
            }
        }
        .onDisappear { motion.stop(); vm.stop() }
    }

    private func obstacleX(_ ob: RollViewModel.Obstacle, _ w: CGFloat) -> CGFloat {
        let laneX = (ob.lane - 50) / 50                       // -1…1
        return w * (0.5 + laneX * (0.08 + ob.z * 0.42))       // converge at the horizon
    }
}

private struct PerspectiveLines: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let vp = CGPoint(x: r.midX, y: r.height * 0.34)
        for fx in stride(from: -0.7, through: 1.7, by: 0.4) {
            p.move(to: vp); p.addLine(to: CGPoint(x: r.width * fx, y: r.maxY))
        }
        for fy in [0.50, 0.66, 0.82] {
            p.move(to: CGPoint(x: 0, y: r.height * fy)); p.addLine(to: CGPoint(x: r.width, y: r.height * fy))
        }
        return p
    }
}

private struct ObstacleView: View {
    let kind: Int
    var body: some View {
        switch kind {
        case 0: Capsule().fill(Color(hex: "8A6A3F")).frame(width: 60, height: 24)         // log
        case 1: Ellipse().fill(Color(hex: "8D8576")).frame(width: 50, height: 40)          // rock
        case 2: Rectangle().fill(Color(hex: "B89160")).frame(width: 66, height: 30)        // fence
                    .overlay(Rectangle().stroke(Color.crInk.opacity(0.3), lineWidth: 2))
        default: Image(systemName: "leaf.fill").font(.system(size: 30)).foregroundStyle(.crGrassLo) // grass
        }
    }
}
