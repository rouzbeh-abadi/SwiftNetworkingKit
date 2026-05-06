//
//  MockHTTPSession.swift
//  SwiftNetworkingKitTests
//
//  Created by Rouzbeh Abadi on 2024.
//

import Foundation
@testable import SwiftNetworkingKit

final class MockHTTPSession: HTTPSession, @unchecked Sendable {

    private let handler: (URLRequest) throws -> (Data, URLResponse)
    private(set) var lastRequest: URLRequest?

    init(handler: @escaping (URLRequest) throws -> (Data, URLResponse)) {
        self.handler = handler
    }

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        lastRequest = request
        return try handler(request)
    }

    static func stub(statusCode: Int, data: Data = Data()) -> MockHTTPSession {
        MockHTTPSession { request in
            let response = HTTPURLResponse(
                url: request.url ?? URL(string: "https://stub")!,
                statusCode: statusCode,
                httpVersion: nil,
                headerFields: nil
            )!
            return (data, response)
        }
    }
}
