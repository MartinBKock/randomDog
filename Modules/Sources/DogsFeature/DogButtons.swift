//
//  DogButtons.swift
//  Modules
//
//  Created by Martin Kock on 29/03/2026.
//

import SwiftUI

public struct DogNextAndPrevButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration
            .label
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .glassEffect()
    }
}
