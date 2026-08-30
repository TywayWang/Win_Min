//
//  Win_MinApp.swift
//  Win-Min
//
//  Created by TyWeywANG on 2026/1/7.
//

import SwiftUI

@main
struct Win_MinApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}
