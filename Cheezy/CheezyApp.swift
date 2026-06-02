//
//  CheezyApp.swift
//  Cheezy
//

import SwiftUI

@main
struct CheezyApp: App {
    @State private var store = GameStore()
    var body: some Scene {
        WindowGroup {
            ContentView().environment(store)
        }
    }
}
