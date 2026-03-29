//
//  ProcessInfo+.swift
//  AppFeature
//
//  Created by Martin Kock Bergmann on 26/03/26.
//

import Foundation

extension ProcessInfo {
    static var isUITesting: Bool {
        processInfo.arguments.contains("ui-testing")
    }
}
