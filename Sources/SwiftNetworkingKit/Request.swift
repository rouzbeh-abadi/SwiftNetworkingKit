//
//  Request.swift
//  SwiftNetworkingKit
//
//  Created by Rouzbeh Abadi on 2024.
//

import Foundation

public protocol Request: Sendable {
    var baseURL: URL { get }
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String] { get }
    var queryItems: [URLQueryItem] { get }
    var parameters: [String: Any]? { get }
    var contentType: ContentType? { get }
    var timeoutInterval: TimeInterval { get }
}

// MARK: - Defaults

public extension Request {
    var headers: [String: String] { [:] }
    var queryItems: [URLQueryItem] { [] }
    var parameters: [String: Any]? { nil }
    var contentType: ContentType? { nil }
    var timeoutInterval: TimeInterval { 30 }
}

// MARK: - URLRequest Construction

public extension Request {

    func asURLRequest() throws -> URLRequest {
        var components = URLComponents()
        components.scheme = baseURL.scheme
        components.host = baseURL.host
        components.port = baseURL.port
        components.path = baseURL.path + path

        if !queryItems.isEmpty {
            components.queryItems = queryItems
        }

        guard let url = components.url else {
            throw NetworkError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.timeoutInterval = timeoutInterval

        if let parameters {
            do {
                request.httpBody = try JSONSerialization.data(withJSONObject: parameters)
            } catch {
                throw NetworkError.encodingFailed(error.localizedDescription)
            }
        }

        if let contentType {
            request.setValue(contentType.rawValue, forHTTPHeaderField: "Content-Type")
        } else if parameters != nil {
            request.setValue(ContentType.json.rawValue, forHTTPHeaderField: "Content-Type")
        }

        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }

        return request
    }
}
