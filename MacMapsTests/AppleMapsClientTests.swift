//
//  AppleMapsClientTests.swift
//  MacMapsTests
//
//  Created by Brad Leege on 12/24/26.
//

import CoreLocation
import Foundation
import Testing
@testable import MacMaps

struct AppleMapsClientTests {

    @Test func sendsTheQueryAndConvertsEveryResult() async throws {
        let search = StubAppleMapsSearch(result: .success([
            AppleMapsSearchResult(name: "Capitol", latitude: 43.0747, longitude: -89.3842),
            AppleMapsSearchResult(name: "Airport", latitude: 43.1399, longitude: -89.3375)
        ]))

        let placemarks = try await DefaultAppleMapsClient(search: search).geocode("Madison")

        #expect(search.queries == ["Madison"])
        #expect(placemarks.map(\.name) == ["Capitol", "Airport"])
        #expect(placemarks.map { $0.location?.coordinate.latitude } == [43.0747, 43.1399])
        #expect(placemarks.map { $0.location?.coordinate.longitude } == [-89.3842, -89.3375])
    }

    @Test func passesSearchErrorsThrough() async {
        let search = StubAppleMapsSearch(result: .failure(URLError(.notConnectedToInternet)))

        await #expect(throws: URLError(.notConnectedToInternet)) {
            try await DefaultAppleMapsClient(search: search).geocode("Nowhere")
        }
    }
}

private final class StubAppleMapsSearch: AppleMapsSearch {
    private(set) var queries = [String]()
    private let result: Result<[AppleMapsSearchResult], Error>

    init(result: Result<[AppleMapsSearchResult], Error>) {
        self.result = result
    }

    func results(for query: String) async throws -> [AppleMapsSearchResult] {
        queries.append(query)
        return try result.get()
    }
}
