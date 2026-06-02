//
//  ContentView.swift
//  Cheezy — navigation root (Flow A: Home → Make → Wrap → Roll → Result → History).
//

import SwiftUI

enum Route: Hashable {
    case make, wrap, roll
    case result(RunRecord)
    case history
}

struct ContentView: View {
    @State private var path: [Route] = []

    var body: some View {
        NavigationStack(path: $path) {
            HomeView(path: $path)
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .make:          MakeView(path: $path)
                    case .wrap:          WrapView(path: $path)
                    case .roll:          RollView(path: $path)
                    case .result(let r): ResultView(record: r, path: $path)
                    case .history:       HistoryView(path: $path)
                    }
                }
        }
        .tint(.crInk)
    }
}
