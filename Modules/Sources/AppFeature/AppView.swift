//
//  AppView.swift
//  AppFeature
//
//  Created by Martin Bergmann on 26/03/2026.
//

import SwiftUI

public struct AppView: View {
    @Environment(AppController.self)
    private var controller

    public init(
    ) {}

    public var body: some View {
        TabsView()
            .environment(controller.dogController)
    }
}

// MARK: - Previews

#Preview {
    AppView()
}
