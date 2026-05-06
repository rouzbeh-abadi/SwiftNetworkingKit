//
//  NetworkError.swift
//  SwiftNetworkingKit
//
//  Created by Rouzbeh Abadi on 2024.
//

import Foundation

public enum NetworkError: Error, Sendable, Equatable {
    case invalidURL
    case noResponse
    case unauthorized
    case forbidden
    case notFound
    case serverError(statusCode: Int)
    case httpError(statusCode: Int, data: Data)
    case decodingFailed(String)
    case encodingFailed(String)
    case timeout
    case noConnection
    case cancelled
}

extension NetworkError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL."
        case .noResponse:
            return "No response from server."
        case .unauthorized:
            return "Authentication required."
        case .forbidden:
            return "Access denied."
        case .notFound:
            return "Resource not found."
        case .serverError(let code):
            return "Server error (\(code))."
        case .httpError(let code, _):
            return "HTTP error (\(code))."
        case .decodingFailed(let message):
            return "Decoding failed: \(message)"
        case .encodingFailed(let message):
            return "Encoding failed: \(message)"
        case .timeout:
            return "Request timed out."
        case .noConnection:
            return "No network connection."
        case .cancelled:
            return "Request cancelled."
        }
    }
}
