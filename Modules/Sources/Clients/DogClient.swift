//
//  DogClient.swift
//  Clients
//
//  Created by Martin Kock Bergmann on 26/03/26.
//

import DataStore
import Dependencies
import Foundation

public struct DogClient: Sendable {
    public var getRandomDogs: @Sendable () async -> Void
    public var updateDog: @Sendable (RandomDog) async -> Void

}

extension DogClient: DependencyKey {
    public static var liveValue: DogClient {
        @Dependency(\.dogAPIClient) var dogApi
        @Dependency(\.dogDatabaseClient) var dogDatabase

        return DogClient(
            getRandomDogs: {
                do {
                    let dogResponse = try await dogApi.randomImages(3)
                    try await dogDatabase.saveDogsToDB(dogResponse)
                } catch {
                    print("Error saving dogs to database: \(error.localizedDescription)")
                }
            },
            updateDog: { dog in
                do {
                    try await dogDatabase.editDogInDB(dog)
                } catch {
                    print("Error editing dog in database: \(error.localizedDescription)")
                }
            }
        )
    }
}

public extension DependencyValues {
    var dogClient: DogClient {
        get { self[DogClient.self] }
        set { self[DogClient.self] = newValue }
    }
}
