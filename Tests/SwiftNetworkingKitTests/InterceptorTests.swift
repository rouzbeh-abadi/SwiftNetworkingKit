//
//  InterceptorTests.swift
//  SwiftNetworkingKitTests
//
//  Created by Rouzbeh Abadi on 2024.
//

import Testing
import Foundation
@testable import SwiftNetworkingKit

@Suite("Interceptors")
struct InterceptorTests {

    @Test("AuthInterceptor adds bearer token")
    func addsToken() async throws {
        let session = MockHTTPSession.stub(statusCode: 200)

        let auth = AuthInterceptor { "my-token" }
        let client = NetworkClient(session: session, requestInterceptors: [auth])

        _ = try await client.send(TestAPI.getUser(id: 1))

        #expect(session.lastRequest?.value(forHTTPHeaderField: "Authorization") == "Bearer my-token")
    }

    @Test("AuthInterceptor skips when no token")
    func skipsWhenNil() async throws {
        let session = MockHTTPSession.stub(statusCode: 200)

        let auth = AuthInterceptor { nil }
        let client = NetworkClient(session: session, requestInterceptors: [auth])

        _ = try await client.send(TestAPI.getUser(id: 1))

        #expect(session.lastRequest?.value(forHTTPHeaderField: "Authorization") == nil)
    }
}
