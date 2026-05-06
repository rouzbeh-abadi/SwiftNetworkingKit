//
//  NetworkResponse.swift
//  SwiftNetworkingKit
//
//  Created by Rouzbeh Abadi on 2024.
//

import Foundation

public struct NetworkResponse<T: Sendable>: @unchecked Sendable {
    public let data: T
    public let statusCode: Int
    public let headers: [AnyHashable: Any]
}
