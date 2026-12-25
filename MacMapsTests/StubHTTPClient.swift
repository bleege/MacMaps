//
//  StubHTTPClient.swift
//  MacMapsTests
//
//  Created by Brad Leege on 12/25/26.
//

import Foundation
@testable import MacMaps

final class StubHTTPClient: HTTPClient {
    private(set) var requestedURLs = [URL]()
    private let result: Result<Data, Error>

    init(result: Result<Data, Error>) {
        self.result = result
    }

    convenience init(returning json: String) {
        self.init(result: .success(Data(json.utf8)))
    }

    func data(from url: URL) async throws -> Data {
        requestedURLs.append(url)
        return try result.get()
    }
}
