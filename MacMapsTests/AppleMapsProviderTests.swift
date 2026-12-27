//
//  AppleMapsProviderTests.swift
//  MacMapsTests
//
//  Created by Brad Leege on 12/24/26.
//

import CoreLocation
import Foundation
import Testing
@testable import MacMaps

struct AppleMapsProviderTests {

    @Test func sendsTheQueryAndConvertsEveryResult() async throws {
        let searchClient = MockPlaceSearchClient(result: .success([
            PlaceSearchResult(name: "Capitol", latitude: 43.0747, longitude: -89.3842),
            PlaceSearchResult(name: "Airport", latitude: 43.1399, longitude: -89.3375)
        ]))

        let placemarks = try await DefaultAppleMapsProvider(searchClient: searchClient).geocode("Madison")

        #expect(searchClient.queries == ["Madison"])
        #expect(placemarks.map(\.name) == ["Capitol", "Airport"])
        #expect(placemarks.map { $0.location?.coordinate.latitude } == [43.0747, 43.1399])
        #expect(placemarks.map { $0.location?.coordinate.longitude } == [-89.3842, -89.3375])
    }

    @Test func passesSearchErrorsThrough() async {
        let searchClient = MockPlaceSearchClient(result: .failure(URLError(.notConnectedToInternet)))

        await #expect(throws: URLError(.notConnectedToInternet)) {
            try await DefaultAppleMapsProvider(searchClient: searchClient).geocode("Nowhere")
        }
    }
}

private final class MockPlaceSearchClient: PlaceSearchClient {
    private(set) var queries = [String]()
    private let result: Result<[PlaceSearchResult], Error>

    init(result: Result<[PlaceSearchResult], Error>) {
        self.result = result
    }

    func results(for query: String) async throws -> [PlaceSearchResult] {
        queries.append(query)
        return try result.get()
    }
}
