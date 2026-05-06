//
//  HTTPMethod.swift
//  SwiftNetworkingKit
//
//  Created by Rouzbeh Abadi on 2024.
//

import Foundation

public enum HTTPMethod: String, Sendable {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case patch = "PATCH"
    case delete = "DELETE"
    case head = "HEAD"
}
