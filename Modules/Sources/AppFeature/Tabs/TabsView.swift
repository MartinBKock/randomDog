//
//  TabsView.swift
//  AppFeature
//
//  Created by Martin Bergmann on 26/03/2026.
//

import AsyncImage
import Clients
import DataStore
import Dependencies
import DogsFeature
import SQLiteData
import SwiftUI

public struct TabsView: View {
    @Environment(AppController.self)
    private var controller

    public init() {}

    public var body: some View {
        @Bindable var controller = controller

        TabView(
            selection: Binding(
                get: { controller.state.selectedTab },
                set: { controller.send(.tabSelected($0)) }
            )
        ) {
            RandomDogsView()
                .tabItem {
                    Label(
                        String(localized: "DOG_TAB", bundle: .module),
                        systemImage: "dog"
                    )
                }
                .tag(AppController.Tab.randomDogs)

            DogGalleryView()
                .tabItem {
                    Label(
                        String(localized: "GALLERY_TAB", bundle: .module),
                        systemImage: "photo"
                    )
                }
                .tag(AppController.Tab.gallery)
        }
    }
}

// MARK: - Previews

#Preview {
    TabsView()
        .tint(.orange)
        .environment(AppController())
}
