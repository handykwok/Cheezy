//
//  CheezyApp.swift
//  Cheezy
//

import SwiftUI

@main
struct CheezyApp: App {
    @State private var store = GameStore()

    init() { Art.registerFonts() }   // register the bundled marker/crayon faces once

    var body: some Scene {
        WindowGroup {
            ContentView().environment(store)
        }
    }
}
