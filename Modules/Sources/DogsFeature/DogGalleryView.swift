//
//  DogGalleryView.swift
//  Modules
//
//  Created by Martin Kock on 29/03/2026.
//

import AsyncImage
import DataStore
import SQLiteData
import SwiftUI

public struct DogGalleryView: View {
    @FetchAll(
        RandomDog
            .where { $0.isFavorite }
    )
    var favoriteDogs: [RandomDog]

    @State
    private var navPath = NavigationPath()

    @Environment(DogController.self)
    private var dogController

    @Namespace
    private var namespace

    public init() {}

    public var body: some View {
        @Bindable var controller = dogController
        NavigationStack(path: $controller.state.favoritesNavPath) {
            VStack {
                if favoriteDogs.count > 0 {
                    let columns = Array(repeating: GridItem(.flexible(), spacing: 2), count: 3)
                    ScrollView {
                        LazyVGrid(columns: columns) {
                            ForEach(favoriteDogs) { dog in
                                Color.clear
                                    .aspectRatio(1, contentMode: .fit)
                                    .overlay(
                                        CachedAsyncImage(url: dog.imageUrl!) { image in
                                            image
                                                .resizable()
                                                .scaledToFill()
                                        }
                                    )
                                    .clipped()
                                    .matchedTransitionSource(id: dog.id, in: namespace)
                                    .onTapGesture {
                                        controller.send(.navigateToFavoriteDetails(dog))
                                    }
                            }
                        }
                    }.navigationDestination(for: RandomDog.self) { dog in
                        DogGalleryDetail(dog: dog)
                            .navigationTransition(.zoom(sourceID: dog.id, in: namespace))
                    }

                } else {
                    ContentUnavailableView {
                        Label(
                            String(localized: "NO_FAVORITE_DOGS", bundle: .module),
                            systemImage: "dog.fill"
                        )
                    } description: {
                        Text("NO_FAVORITE_DOGS_AVAILABLE", bundle: .module)
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .title) {
                    Text("FAVORITE_DOGS_GALLERY_TITLE", bundle: .module)
                        .font(.title)
                        .bold()
                }
            }
        }
    }
}

struct DogGalleryDetail: View {
    @Environment(DogController.self)
    private var dogController

    @Environment(\.dismiss)
    private var dismiss

    @State
    private var showUnfavoriteAlert = false

    private var dog: RandomDog

    init(dog: RandomDog) {
        self.dog = dog
    }

    var body: some View {
        DogCell(dog: dog)
            .alert(
                String(localized: "UNFAVORITE_ALERT_TITLE", bundle: .module),
                isPresented: $showUnfavoriteAlert
            ) {
                Button(
                    String(localized: "UNFAVORITE_CONFIRM", bundle: .module),
                    role: .destructive
                ) {
                    dogController.send(.favoriteButtonAction(dog))
                    dismiss()
                }
                Button(
                    String(localized: "CANCEL_ALERT", bundle: .module),
                    role: .cancel
                ) {}
            } message: {
                Text(
                    String(
                        localized: "UNFAVORITE_ALERT_MESSAGE \(dog.breed ?? "")",
                        bundle: .module
                    )
                )
            }
            .toolbar {
                ToolbarItem(placement: .title) {
                    Text(dog.breed ?? "")
                        .font(.title)
                        .bold()
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        if dog.isFavorite {
                            showUnfavoriteAlert = true
                        }
                    } label: {
                        Image(systemName: dog.isFavorite ? "heart.fill" : "heart")
                            .bold()
                    }
                }
            }
    }
}
