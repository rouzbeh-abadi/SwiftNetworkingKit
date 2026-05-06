//
//  NetworkClient.swift
//  SwiftNetworkingKit
//
//  Created by Rouzbeh Abadi on 2024.
//

import Foundation

public final class NetworkClient: Sendable {

    private let session: HTTPSession
    private let requestInterceptors: [RequestInterceptor]
    private let responseInterceptors: [ResponseInterceptor]
    private let decoder: JSONDecoder

    public init(
        session: HTTPSession = URLSession.shared,
        requestInterceptors: [RequestInterceptor] = [],
        responseInterceptors: [ResponseInterceptor] = [],
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.session = session
        self.requestInterceptors = requestInterceptors
        self.responseInterceptors = responseInterceptors
        self.decoder = decoder
    }

    // MARK: - Public

    public func send<T: Decodable & Sendable>(
        _ request: Request,
        expecting type: T.Type
    ) async throws -> NetworkResponse<T> {
        let raw = try await execute(request)
        do {
            let decoded = try decoder.decode(T.self, from: raw.data)
            return NetworkResponse(data: decoded, statusCode: raw.statusCode, headers: raw.headers)
        } catch let error as DecodingError {
            throw NetworkError.decodingFailed(error.localizedDescription)
        }
    }

    public func send(_ request: Request) async throws -> NetworkResponse<Data> {
        try await execute(request)
    }

    // MARK: - Private

    private func execute(_ request: Request) async throws -> NetworkResponse<Data> {
        var urlRequest = try request.asURLRequest()

        for interceptor in requestInterceptors {
            urlRequest = try await interceptor.intercept(urlRequest)
        }

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: urlRequest)
        } catch let error as URLError {
            throw mapURLError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.noResponse
        }

        var processedData = data
        for interceptor in responseInterceptors {
            processedData = try await interceptor.intercept(processedData, response: response)
        }

        let statusCode = httpResponse.statusCode

        guard (200..<300).contains(statusCode) else {
            throw mapStatusCode(statusCode, data: processedData)
        }

        return NetworkResponse(data: processedData, statusCode: statusCode, headers: httpResponse.allHeaderFields)
    }

    private func mapStatusCode(_ code: Int, data: Data) -> NetworkError {
        switch code {
        case 401: return .unauthorized
        case 403: return .forbidden
        case 404: return .notFound
        case 500...599: return .serverError(statusCode: code)
        default: return .httpError(statusCode: code, data: data)
        }
    }

    private func mapURLError(_ error: URLError) -> NetworkError {
        switch error.code {
        case .timedOut: return .timeout
        case .notConnectedToInternet, .networkConnectionLost: return .noConnection
        case .cancelled: return .cancelled
        default: return .httpError(statusCode: error.errorCode, data: Data())
        }
    }
}
