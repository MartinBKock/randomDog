//
//  DogDatabaseClient.swift
//  Clients
//
//  Created by Martin Kock Bergmann on 26/03/26.
//

import DataStore
import Dependencies
import Foundation

public struct DogDatabaseClient: Sendable {
    public var saveDogsToDB: @Sendable (DogAPIResponse) async throws -> Void
    public var editDogInDB: @Sendable (RandomDog) async throws -> Void
}

extension DogDatabaseClient: DependencyKey {
    public static var liveValue: DogDatabaseClient {
        @Dependency(\.defaultDatabase) var database

        return DogDatabaseClient(
            saveDogsToDB: { response in
                try database.write { db in
                    for dog in response.images {
                        let randomDog = RandomDog(imageURLString: dog)
                        try RandomDog
                            .insert {
                                randomDog
                            } onConflictDoUpdate: { updates in
                                updates.imageURLString = randomDog.id
                                updates.hasBeenShown = false
                            }.execute(db)
                    }
                }
            },
            editDogInDB: { dog in
                try database.write { db in
                    try RandomDog
                        .update { update in
                            update.isFavorite = dog.isFavorite
                        }
                        .where { $0.imageURLString.eq(dog.imageURLString) }
                        .execute(db)
                }
            }
        )
    }

    public static var testValue: DogDatabaseClient {
        .liveValue
    }
}

public extension DependencyValues {
    var dogDatabaseClient: DogDatabaseClient {
        get { self[DogDatabaseClient.self] }
        set { self[DogDatabaseClient.self] = newValue }
    }
}
