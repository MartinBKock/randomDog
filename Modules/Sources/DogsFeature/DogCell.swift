//
//  DogCell.swift
//  Modules
//
//  Created by Martin Kock on 29/03/2026.
//

import AsyncImage
import DataStore
import SwiftUI

public struct DogCell: View {
    private var dog: RandomDog

    public init(dog: RandomDog) {
        self.dog = dog
    }

    public var body: some View {
        VStack(alignment: .center) {
            Spacer()
            CachedAsyncImage(url: dog.imageUrl!) { image in
                image
                    .resizable()
                    .scaledToFill()
                    .aspectRatio(contentMode: .fit)
            }
            .frame(maxWidth: .infinity)
            Spacer()
        }
    }
}
