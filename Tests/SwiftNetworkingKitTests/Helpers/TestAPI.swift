//
//  TestAPI.swift
//  SwiftNetworkingKitTests
//
//  Created by Rouzbeh Abadi on 2024.
//

import Foundation
@testable import SwiftNetworkingKit

enum TestAPI: Request {

    case getUser(id: Int)
    case createUser(name: String)
    case updateUser(id: Int, name: String)
    case deleteUser(id: Int)
    case searchUsers(query: String, page: Int)

    static let urls = URLRegistry([
        "api": URL(string: "https://api.example.com")!
    ])

    var baseURL: URL {
        TestAPI.urls["api"] ?? URL(string: "https://fallback.example.com")!
    }

    var path: String {
        switch self {
        case .getUser(let id):
            return "/users/\(id)"
        case .createUser:
            return "/users"
        case .updateUser(let id, _):
            return "/users/\(id)"
        case .deleteUser(let id):
            return "/users/\(id)"
        case .searchUsers:
            return "/users/search"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .getUser, .searchUsers: return .get
        case .createUser: return .post
        case .updateUser: return .put
        case .deleteUser: return .delete
        }
    }

    var body: Data? {
        switch self {
        case .createUser(let name):
            return try? JSONEncoder().encode(["name": name])
        case .updateUser(_, let name):
            return try? JSONEncoder().encode(["name": name])
        default:
            return nil
        }
    }

    var contentType: ContentType? {
        switch self {
        case .createUser, .updateUser: return .json
        default: return nil
        }
    }

    var queryItems: [URLQueryItem] {
        switch self {
        case .searchUsers(let query, let page):
            return [
                URLQueryItem(name: "q", value: query),
                URLQueryItem(name: "page", value: "\(page)")
            ]
        default:
            return []
        }
    }
}

struct TestUser: Codable, Sendable, Equatable {
    let id: Int
    let name: String
}
