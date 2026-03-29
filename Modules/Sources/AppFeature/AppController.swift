//
//  AppFeature.swift
//  AppFeature
//
//  Created by Martin Bergmann on 26/03/2026.
//

import DogsFeature
import SwiftUI

@MainActor
@Observable
public final class AppController {
    public enum Tab: CaseIterable, Equatable, Hashable, Sendable {
        case randomDogs
        case gallery
    }

    public struct State {
        var selectedTab: Tab = .randomDogs
    }

    public enum Action {
        case appDelegate(AppDelegateController.Action)
        case didChangeScenePhase(ScenePhase)
        case tabSelected(Tab)
    }

    public let appDelegateController = AppDelegateController()
    public let dogController = DogController()

    private(set) var state: State

    public init() {
        self.state = State()
        dogController.send(.initial)
    }

    public func send(_ action: Action) {
        switch action {
        case .appDelegate(let delegateAction):
            appDelegateController.send(delegateAction)

        case .didChangeScenePhase:
            break

        case .tabSelected(let tab):
            state.selectedTab = tab
        }
    }
}
