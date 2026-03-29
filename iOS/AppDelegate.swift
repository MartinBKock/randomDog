//
//  AppDelegate.swift
//  Template
//
//  Created by Martin Bergmann on 06/05/2025.
//

import AppFeature
import SwiftUI

final class AppDelegate: NSObject, UIApplicationDelegate {
    let controller = AppController()

    // swiftlint:disable discouraged_optional_collection unused_parameter
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication
            .LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        controller.send(.appDelegate(.didFinishLaunching))
        return true
    }
    // swiftlint:enable discouraged_optional_collection unused_parameter
}
