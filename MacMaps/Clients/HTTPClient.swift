//
//  HTTPClient.swift
//  MacMaps
//
//  Created by Brad Leege on 12/25/26.
//

import Foundation

/// Fetches data for the web based vendor providers without exposing URLSession.
protocol HTTPClient {
    func data(from url: URL) async throws -> Data
}

struct DefaultHTTPClient: HTTPClient {

    func data(from url: URL) async throws -> Data {
        try await URLSession.shared.data(from: url).0
    }
}
