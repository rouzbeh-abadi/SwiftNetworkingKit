//
//  HTTPSession.swift
//  SwiftNetworkingKit
//
//  Created by Rouzbeh Abadi on 2024.
//

import Foundation

public protocol HTTPSession: Sendable {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

extension URLSession: HTTPSession {}
