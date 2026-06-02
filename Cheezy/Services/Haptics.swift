//
//  Haptics.swift
//  Cheezy — Iteration-1 feedback #1: haptic feedback on appropriate interactions.
//
//  Thin wrapper over UIFeedbackGenerator with pre-warmed generators so the first hit
//  isn't late. Call `Haptics.prepare()` on a screen's .onAppear, then fire the verbs:
//    tick()   — tiny pulse per shake bump
//    select() — picking a variety / eye / hat / tab
//    tap()    — pressing a sticker button
//    boost()  — flick speed-up
//    bonk()   — collision (the loud one)  ← pairs with the on-screen collision cue
//    success()— new personal best / escaped
//    warn()   — splat (run ended by losing all lives)
//

import UIKit

enum Haptics {
    private static let light = UIImpactFeedbackGenerator(style: .light)
    private static let medium = UIImpactFeedbackGenerator(style: .medium)
    private static let heavy = UIImpactFeedbackGenerator(style: .heavy)
    private static let rigid = UIImpactFeedbackGenerator(style: .rigid)
    private static let selection = UISelectionFeedbackGenerator()
    private static let notify = UINotificationFeedbackGenerator()

    static func prepare() {
        light.prepare(); medium.prepare(); heavy.prepare(); rigid.prepare()
        selection.prepare(); notify.prepare()
    }

    static func tick()    { light.impactOccurred(intensity: 0.55); light.prepare() }
    static func tap()     { medium.impactOccurred(); medium.prepare() }
    static func boost()   { rigid.impactOccurred(intensity: 0.9); rigid.prepare() }
    static func bonk()    { heavy.impactOccurred(); heavy.prepare() }
    static func thump()   { heavy.impactOccurred(intensity: 1.0); heavy.prepare() }   // strong — shake-to-grow
    static func select()  { selection.selectionChanged(); selection.prepare() }
    static func success() { notify.notificationOccurred(.success); notify.prepare() }
    static func warn()    { notify.notificationOccurred(.warning); notify.prepare() }
}
