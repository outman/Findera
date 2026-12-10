//
//  FinderaApp.swift
//  Findera
//

import SwiftUI

@main
struct FinderaApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        Settings {
            SettingsView(settings: .shared)
        }
    }
}
