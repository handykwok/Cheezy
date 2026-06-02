//
//  ContentView.swift
//  Cheezy — navigation root.
//  Hill & Album are real tabs (instant switch via the persistent bottom Dock).
//  Flow: Home → Decorate → Make (shake) → Roll → Result, pushed on top of the tab root.
//

import SwiftUI

enum Route: Hashable {
    case decorate, make, roll
    case result(RunRecord)
}

struct ContentView: View {
    @State private var path: [Route] = []
    @State private var tab: DockTab = .hill

    var body: some View {
        NavigationStack(path: $path) {
            ZStack(alignment: .bottom) {
                // tab content
                Group {
                    switch tab {
                    case .hill:  HomeView(path: $path)
                    case .album: AlbumView(path: $path)
                    }
                }
                // persistent dock — switches tabs instantly, like a tab bar
                Dock(
                    active: tab,
                    onHill: { tab = .hill },
                    onAlbum: { tab = .album })
                    .padding(.bottom, 20)
            }
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .decorate:      DecorateView(path: $path)
                case .make:          MakeView(path: $path)
                case .roll:          RollView(path: $path)
                case .result(let r): ResultView(record: r, path: $path)
                }
            }
        }
        .tint(.crInk)
    }
}

// MARK: - Bottom dock (Hill / Album)
enum DockTab { case hill, album }

struct Dock: View {
    var active: DockTab
    var onHill: () -> Void
    var onAlbum: () -> Void
    var body: some View {
        // Pinned to full width so the bar is identical on Hill and Album (feedback #1).
        HStack(spacing: 8) {
            tab(.hill, "hill", .star, onHill)
            tab(.album, "album", .loop, onAlbum)
        }
        .frame(maxWidth: .infinity)
        .padding(7)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous).fill(.crBone)
                .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(.crInk, lineWidth: 3))
                .shadow(color: .black.opacity(0.3), radius: 0, x: 5, y: 6)
        )
        .padding(.horizontal, 14)
    }

    private func tab(_ id: DockTab, _ label: String, _ doodle: Doodle, _ action: @escaping () -> Void) -> some View {
        let on = active == id
        return Button {
            if !on { Haptics.select() }
            action()
        } label: {
            VStack(spacing: 2) {
                Scribble(kind: doodle, color: .crInk, size: 22)
                Text(label.uppercased()).font(CRFont.type(10)).foregroundStyle(.crInk)
            }
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(RoundedRectangle(cornerRadius: 15).fill(on ? Color.crCheese : .clear))
            .overlay { if on { RoundedRectangle(cornerRadius: 15).strokeBorder(.crInk, lineWidth: 2) } }
            .opacity(on ? 1 : 0.55)
        }
        .buttonStyle(.plain)
        .animation(.easeOut(duration: 0.15), value: on)
    }
}
