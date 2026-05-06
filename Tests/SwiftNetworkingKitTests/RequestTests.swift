//
//  RequestTests.swift
//  SwiftNetworkingKitTests
//
//  Created by Rouzbeh Abadi on 2024.
//

import Testing
import Foundation
@testable import SwiftNetworkingKit

@Suite("Request")
struct RequestTests {

    @Test("GET request builds correct URL and method")
    func getRequest() throws {
        let request = try TestAPI.getUser(id: 42).asURLRequest()

        #expect(request.url?.absoluteString == "https://api.example.com/users/42")
        #expect(request.httpMethod == "GET")
        #expect(request.httpBody == nil)
    }

    @Test("POST request includes JSON body and content type")
    func postRequest() throws {
        let request = try TestAPI.createUser(name: "Alice").asURLRequest()

        #expect(request.httpMethod == "POST")
        #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
        #expect(request.httpBody != nil)

        let body = try JSONDecoder().decode([String: String].self, from: request.httpBody ?? Data())
        #expect(body["name"] == "Alice")
    }

    @Test("PUT request uses correct path and method")
    func putRequest() throws {
        let request = try TestAPI.updateUser(id: 5, name: "Bob").asURLRequest()

        #expect(request.url?.absoluteString == "https://api.example.com/users/5")
        #expect(request.httpMethod == "PUT")
        #expect(request.httpBody != nil)
    }

    @Test("DELETE request has no body")
    func deleteRequest() throws {
        let request = try TestAPI.deleteUser(id: 3).asURLRequest()

        #expect(request.httpMethod == "DELETE")
        #expect(request.httpBody == nil)
    }

    @Test("Query items appended to URL")
    func queryItems() throws {
        let request = try TestAPI.searchUsers(query: "swift", page: 2).asURLRequest()
        let urlString = request.url?.absoluteString ?? ""

        #expect(urlString.contains("q=swift"))
        #expect(urlString.contains("page=2"))
    }

    @Test("Default timeout is 30 seconds")
    func defaultTimeout() throws {
        let request = try TestAPI.getUser(id: 1).asURLRequest()
        #expect(request.timeoutInterval == 30)
    }
}
