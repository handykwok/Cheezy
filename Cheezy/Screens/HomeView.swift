//
//  HomeView.swift
//  Cheezy — Home (the hill). Weirdcore diorama + best record + ROLL IT.
//  The hero cheese's eyes follow the gyroscope (feedback #2).
//

import SwiftUI

struct HomeView: View {
    @Environment(GameStore.self) private var store
    @Binding var path: [Route]
    @State private var floaty = false
    @State private var motion = MotionManager()

    private var gaze: CGSize { CGSize(width: motion.tiltX / 1.3, height: motion.tiltY) }

    var body: some View {
        WeirdScreen {
            LinearGradient(colors: [.crSky, Color(crRGB: 0xB9E3C2), .crGrass],
                           startPoint: .top, endPoint: .bottom)
        } content: {
            ZStack {
                decorations

                VStack(spacing: 0) {
                    Spacer().frame(height: 54)
                    VStack(spacing: 8) {
                        RansomText(text: "cheese roll", size: 30).rotationEffect(.degrees(-3))
                        Text("cooper's hill · est. forever · solo")
                            .font(CRFont.type(11)).foregroundStyle(.crInk)
                    }

                    Spacer()

                    // cheese 30% bigger (feedback #4); "that's you!" moved below it (feedback #2)
                    VStack(spacing: 6) {
                        CheeseAvatar(style: store.cheese.style, size: 218, rotation: -3, gaze: gaze)
                            .offset(y: floaty ? -8 : 4)
                        HStack(spacing: 6) {
                            Scribble(kind: .arrow, color: .crInk, size: 24, rotation: -90)   // points up at the cheese
                            Stamp(text: "that's you!", color: .crInk, fontSize: 12, rotation: -3, bg: .crBone)
                        }
                    }

                    Spacer()
                    bottomStack
                    Spacer().frame(height: 96)   // room for the persistent dock
                }
                .frame(maxWidth: .infinity)
            }
        }
        .onAppear {
            motion.start()
            withAnimation(.easeInOut(duration: 3.4).repeatForever(autoreverses: true)) { floaty = true }
        }
        .onDisappear { motion.stop() }
    }

    private var decorations: some View {
        ZStack {
            SunView(size: 62)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(.trailing, 22).padding(.top, 70)
            Cutout(name: "hill-round", width: 560)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .offset(y: 30).opacity(0.95)
            Cutout(name: "fall-boy", width: 76, sticker: true, rotation: 18)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .padding(.leading, 0).padding(.top, 150)
                .offset(y: floaty ? -10 : 0)
            Cutout(name: "run-woman-pink", width: 72, sticker: true, rotation: -4)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .padding(.trailing, 6).padding(.bottom, 168)
                .offset(y: floaty ? 8 : -2)
        }
        .allowsHitTesting(false)
    }

    private var bottomStack: some View {
        VStack(spacing: 12) {
            HStack(spacing: 11) {
                Scribble(kind: .loop, color: .crBlue, size: 26)
                VStack(alignment: .leading, spacing: 1) {
                    Text("YOUR BEST").font(CRFont.type(10)).foregroundStyle(.crInkSoft)
                    if let b = store.best {
                        HStack(alignment: .firstTextBaseline, spacing: 2) {
                            Text("\(b.distance)").font(CRFont.score(22)).foregroundStyle(.crInk)
                            Text("m").font(CRFont.score(12)).foregroundStyle(.crInk)
                            Text("/ \(crTime(b.time))").font(CRFont.score(13)).foregroundStyle(.crInkSoft)
                        }
                    } else {
                        Text("— no rolls yet").font(CRFont.score(15)).foregroundStyle(.crInkSoft)
                    }
                }
            }
            .padding(.vertical, 10).padding(.horizontal, 14)
            .background(
                RoundedRectangle(cornerRadius: 13, style: .continuous).fill(.crCream)
                    .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).strokeBorder(.crInk, lineWidth: 2.5))
                    .shadow(color: .black.opacity(0.3), radius: 0, x: 3, y: 4)
            )
            .rotationEffect(.degrees(-2))

            // sized like the share button (not full-width); green (feedback #9 + #5)
            Button { path = [.decorate] } label: {
                HStack(spacing: 10) {
                    Text("roll it!");
                    Scribble(kind: .zoom, color: .crInk, size: 22)
                }
            }
            .buttonStyle(StickerButton(fill: .crAcid, big: true))
            .rotationEffect(.degrees(0.5))

            Text("down the hill you go. good luck.")
                .font(CRFont.body(14)).italic().foregroundStyle(.crInk)
        }
        .padding(.horizontal, 20)
    }
}

// surreal spinning sun
private struct SunView: View {
    var size: CGFloat
    @State private var spin = false
    var body: some View {
        ZStack {
            ZStack {
                ForEach(0..<12, id: \.self) { i in
                    Capsule().fill(.crCheeseDeep)
                        .frame(width: 4, height: size * 0.8)
                        .rotationEffect(.degrees(Double(i) * 30))
                }
            }
            .rotationEffect(.degrees(spin ? 360 : 0))
            Circle().fill(.crCheese)
                .overlay(Circle().strokeBorder(.crInk, lineWidth: 3))
                .frame(width: size * 0.74, height: size * 0.74)
        }
        .frame(width: size, height: size)
        .onAppear { withAnimation(.linear(duration: 18).repeatForever(autoreverses: false)) { spin = true } }
    }
}
