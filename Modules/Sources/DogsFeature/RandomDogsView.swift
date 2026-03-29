//
//  RandomDogsView.swift
//  Modules
//
//  Created by Martin Kock on 27/03/2026.
//

import AsyncImage
import Clients
import DataStore
import SQLiteData
import SwiftUI

public struct RandomDogsView: View {
    @FetchAll(
        RandomDog
            .where { !$0.hasBeenShown }
    )
    private var dogs: [RandomDog]

    @Environment(DogController.self)
    private var dogController: DogController

    public init() {}

    public var body: some View {
        NavigationStack {
            if let index = dogController.state.currentDogIndex, index < dogs.count {
                VStack {
                    let dog = dogs[index]
                    DogCell(dog: dog)

                    HStack {
                        if index != 0 {
                            Button(action: {
                                dogController.send(.goBackToPreviousDog)
                            }, label: {
                                Text("PREVIOUS_DOG_BUTTON", bundle: .module)
                            })
                            .buttonStyle(DogNextAndPrevButtonStyle())
                        }
                        Spacer()
                        if index != dogs.count - 1 {
                            Button(action: {
                                dogController.send(.goToNextDog)
                            }, label: {
                                Text("NEXT_DOG_BUTTON", bundle: .module)
                            })
                            .buttonStyle(DogNextAndPrevButtonStyle())
                        }
                    }
                    .padding(.all, 16)
                }
                .toolbar(content: {
                    ToolbarItem(placement: .principal) {
                        Text(dogs[index].breed ?? "")
                            .font(.title)
                            .bold()
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            dogController.send(.favoriteButtonAction(dogs[index]))
                        } label: {
                            Image(systemName: dogs[index].isFavorite ? "heart.fill" : "heart")
                                .bold()
                        }
                    }
                })
            } else {
                ProgressView(String(localized: "LOADING_DOGS", bundle: .module))
                    .controlSize(.large)
            }
        }
    }
}
