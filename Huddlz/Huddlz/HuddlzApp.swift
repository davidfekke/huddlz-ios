//
//  HuddlzApp.swift
//  Huddlz
//
//  Created by Micah Woods on 9/6/26.
//

import SwiftUI

@main
struct HuddlzApp: App {
    @UIApplicationDelegateAdaptor(PushNotificationAppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
