//
//  randomdogsApp.swift
//  randomdogs
//
//  Created by Martin Kock on 26/03/2026.
//

import AppFeature
import SwiftUI

@main
struct RandomDogsApp: App {
    @UIApplicationDelegateAdaptor
    private var appDelegate: AppDelegate // swiftlint:disable:this explicit_type_interface

    @Environment(\.scenePhase)
    private var scenePhase // swiftlint:disable:this explicit_type_interface

    var body: some Scene {
        WindowGroup {
            AppView()
                .environment(appDelegate.controller)
                .environment(appDelegate.controller.appDelegateController)
        }
        .onChange(of: scenePhase) { _, newValue in
            appDelegate.controller.send(.didChangeScenePhase(newValue))
        }
    }
}
