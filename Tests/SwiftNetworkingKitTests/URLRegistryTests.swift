//
//  URLRegistryTests.swift
//  SwiftNetworkingKitTests
//
//  Created by Rouzbeh Abadi on 2024.
//

import Testing
import Foundation
@testable import SwiftNetworkingKit

@Suite("URLRegistry")
struct URLRegistryTests {

    @Test("Returns registered URL by key")
    func returnsURL() {
        let registry = URLRegistry([
            "production": URL(string: "https://api.example.com")!,
            "staging": URL(string: "https://staging.example.com")!
        ])

        #expect(registry["production"]?.absoluteString == "https://api.example.com")
        #expect(registry["staging"]?.absoluteString == "https://staging.example.com")
    }

    @Test("Returns nil for unknown key")
    func returnsNilForUnknown() {
        let registry = URLRegistry([:])
        #expect(registry["missing"] == nil)
    }

    @Test("url(for:) and subscript return same value")
    func methodAndSubscript() {
        let url = URL(string: "https://api.example.com")!
        let registry = URLRegistry(["api": url])

        #expect(registry.url(for: "api") == registry["api"])
    }
}
