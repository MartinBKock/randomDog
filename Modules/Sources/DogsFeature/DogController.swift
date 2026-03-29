//
//  AppController.swift
//  Modules
//
//  Created by Martin Kock on 27/03/2026.
//

import Clients
import DataStore
import Dependencies
import SQLiteData
import SwiftUI

@MainActor
@Observable
public final class DogController {
    public struct State {
        var amountOfDogs: Int = 0
        var currentDogIndex: Int? = nil
        public var favoritesNavPath = [RandomDog]()
    }

    public enum Action {
        case initial
        case getThreeRandomDogs
        case updateAmountOfDogs(Int)
        case selectDog(Int)
        case goToNextDog
        case goBackToPreviousDog
        case favoriteButtonAction(RandomDog)
        case navigateToFavoriteDetails(RandomDog)
    }

    var state: State

    public init() {
        self.state = State()
    }

    public func send(_ action: Action) {
        switch action {
        case .initial:
            Task {
                self.send(.getThreeRandomDogs)
                self.send(.selectDog(0))
            }

        case .getThreeRandomDogs:
            @Dependency(\.dogClient)
            var dogClient: DogClient

            @FetchOne(
                RandomDog
                    .where { $0.hasBeenShown.eq(false) }
                    .count()
            )
            var dogCount: Int?

            Task.detached { [weak self] in
                guard let self else { return }
                await dogClient.getRandomDogs()
                let amountOfDogs =  dogCount ?? 0
                await self.send(.updateAmountOfDogs(amountOfDogs))
            }

        case .updateAmountOfDogs(let amountOfDogs):
            self.state.amountOfDogs = amountOfDogs

        case .selectDog(let index):
            self.state.currentDogIndex = index

        case .goToNextDog:
            guard let currentDogIndex = state.currentDogIndex else { return }
            self.state.currentDogIndex = currentDogIndex + 1

            if currentDogIndex >= self.state.amountOfDogs - 2 {
                self.send(.getThreeRandomDogs)
            }

        case .goBackToPreviousDog:
            if let currentDogIndex = state.currentDogIndex, currentDogIndex > 0 {
                self.state.currentDogIndex = currentDogIndex - 1
            }

        case .favoriteButtonAction(var dog):
            @Dependency(\.dogClient)
            var dogClient: DogClient

            dog.isFavorite.toggle()
            Task {
                await dogClient.updateDog(dog)
            }

        case .navigateToFavoriteDetails(let dog):
            self.state.favoritesNavPath.append(dog)
        }
    }
}
