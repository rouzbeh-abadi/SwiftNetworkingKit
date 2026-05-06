//
//  ContentType.swift
//  SwiftNetworkingKit
//
//  Created by Rouzbeh Abadi on 2024.
//

import Foundation

public enum ContentType: String, Sendable {
    case json = "application/json"
    case formURLEncoded = "application/x-www-form-urlencoded"
    case multipartFormData = "multipart/form-data"
    case xml = "application/xml"
    case plainText = "text/plain"
}
