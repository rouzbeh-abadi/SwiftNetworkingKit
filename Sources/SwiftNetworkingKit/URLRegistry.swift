//
//  URLRegistry.swift
//  SwiftNetworkingKit
//
//  Created by Rouzbeh Abadi on 2024.
//

import Foundation

public final class URLRegistry: Sendable {

    private let urls: [String: URL]

    public init(_ entries: [String: URL]) {
        self.urls = entries
    }

    public func url(for key: String) -> URL? {
        urls[key]
    }

    public subscript(_ key: String) -> URL? {
        urls[key]
    }
}
