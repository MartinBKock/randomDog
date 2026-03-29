//
//  AppDelegateReducer.swift
//  AppFeature
//
//  Created by Martin Bergmann on 26/03/2026.
//

import DataStore
import Foundation
import SQLiteData

@Observable
public final class AppDelegateController {
    public struct State: Equatable {
        init() {}
    }

    public enum Action {
        case didFinishLaunching
    }

    public var state: State

    public init() {
        self.state = State()
    }

    func send(_ action: Action) {
        switch action {
        case .didFinishLaunching:
            prepareDependencies { values in
                do {
                    values.defaultDatabase = try DataStore.appDatabase()
                } catch {
                    assertionFailure(
                        "Failed initializing default database: \(error.localizedDescription)"
                    )
                }
            }
        }
    }
}
