//
//  NetworkClientTests.swift
//  SwiftNetworkingKitTests
//
//  Created by Rouzbeh Abadi on 2024.
//

import Testing
import Foundation
@testable import SwiftNetworkingKit

@Suite("NetworkClient")
struct NetworkClientTests {

    @Test("Decodes JSON response")
    func decodesJSON() async throws {
        let data = try JSONEncoder().encode(TestUser(id: 1, name: "Alice"))
        let session = MockHTTPSession.stub(statusCode: 200, data: data)
        let client = NetworkClient(session: session)

        let response = try await client.send(TestAPI.getUser(id: 1), expecting: TestUser.self)

        #expect(response.data == TestUser(id: 1, name: "Alice"))
        #expect(response.statusCode == 200)
    }

    @Test("Returns raw data")
    func returnsRawData() async throws {
        let payload = "raw content".data(using: .utf8) ?? Data()
        let session = MockHTTPSession.stub(statusCode: 200, data: payload)
        let client = NetworkClient(session: session)

        let response = try await client.send(TestAPI.getUser(id: 1))

        #expect(response.data == payload)
    }

    @Test("401 throws unauthorized")
    func unauthorized() async throws {
        let session = MockHTTPSession.stub(statusCode: 401)
        let client = NetworkClient(session: session)

        await #expect(throws: NetworkError.unauthorized) {
            _ = try await client.send(TestAPI.getUser(id: 1))
        }
    }

    @Test("403 throws forbidden")
    func forbidden() async throws {
        let session = MockHTTPSession.stub(statusCode: 403)
        let client = NetworkClient(session: session)

        await #expect(throws: NetworkError.forbidden) {
            _ = try await client.send(TestAPI.getUser(id: 1))
        }
    }

    @Test("404 throws notFound")
    func notFound() async throws {
        let session = MockHTTPSession.stub(statusCode: 404)
        let client = NetworkClient(session: session)

        await #expect(throws: NetworkError.notFound) {
            _ = try await client.send(TestAPI.getUser(id: 1))
        }
    }

    @Test("500 throws serverError")
    func serverError() async throws {
        let session = MockHTTPSession.stub(statusCode: 500)
        let client = NetworkClient(session: session)

        await #expect(throws: NetworkError.serverError(statusCode: 500)) {
            _ = try await client.send(TestAPI.getUser(id: 1))
        }
    }

    @Test("Invalid JSON throws decodingFailed")
    func decodingFailed() async throws {
        let session = MockHTTPSession.stub(statusCode: 200, data: "not json".data(using: .utf8) ?? Data())
        let client = NetworkClient(session: session)

        do {
            _ = try await client.send(TestAPI.getUser(id: 1), expecting: TestUser.self)
            Issue.record("Should have thrown")
        } catch let error as NetworkError {
            if case .decodingFailed = error {} else {
                Issue.record("Expected decodingFailed, got \(error)")
            }
        }
    }
}
