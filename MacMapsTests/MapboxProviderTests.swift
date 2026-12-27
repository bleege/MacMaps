//
//  MapboxProviderTests.swift
//  MacMapsTests
//
//  Created by Brad Leege on 12/24/26.
//

import CoreLocation
import Foundation
import Testing
@testable import MacMaps

struct MapboxProviderTests {

    @Test func escapesReservedCharactersInTheQuery() async throws {
        let httpClient = StubHTTPClient(returning: #"{"type": "FeatureCollection", "features": []}"#)

        _ = try await DefaultMapboxProvider(httpClient: httpClient).geocode("A&B/C? D")

        let url = try #require(httpClient.requestedURLs.first).absoluteString
        #expect(url.hasPrefix("https://api.mapbox.com/geocoding/v5/mapbox.places/A%26B%2FC%3F%20D.json?access_token="))
    }

    @Test func returnsOnlyTheFirstResult() async throws {
        let placemarks = try await makeProvider(returning: """
            {"type": "FeatureCollection", "features": [
              {"type": "Feature", "properties": {}, "geometry": {"type": "Point", "coordinates": [-89.38, 43.07]}},
              {"type": "Feature", "properties": {}, "geometry": {"type": "Point", "coordinates": [-86.75, 34.7]}}
            ]}
            """).geocode("Madison")

        #expect(placemarks.count == 1)
        let coordinate = try #require(placemarks.first?.location?.coordinate)
        #expect(coordinate.latitude == 43.07)
        #expect(coordinate.longitude == -89.38)
    }

    @Test func returnsNothingWhenThereAreNoFeatures() async throws {
        let placemarks = try await makeProvider(returning: """
            {"type": "FeatureCollection", "features": []}
            """).geocode("Nowhere")

        #expect(placemarks.isEmpty)
    }

    @Test func returnsNothingWhenTheFirstFeatureIsNotAPoint() async throws {
        let placemarks = try await makeProvider(returning: """
            {"type": "FeatureCollection", "features": [
              {"type": "Feature", "properties": {},
               "geometry": {"type": "LineString", "coordinates": [[-89, 43], [-88, 42]]}}]}
            """).geocode("Nowhere")

        #expect(placemarks.isEmpty)
    }

    @Test func throwsOnAnUnexpectedResponse() async {
        await #expect(throws: DecodingError.self) {
            try await makeProvider(returning: #"{"message": "Not Authorized"}"#).geocode("Madison")
        }
    }

    @Test func passesNetworkErrorsThrough() async {
        let httpClient = StubHTTPClient(result: .failure(URLError(.notConnectedToInternet)))
        let provider = DefaultMapboxProvider(httpClient: httpClient)

        await #expect(throws: URLError(.notConnectedToInternet)) { try await provider.geocode("Madison") }
    }

    private func makeProvider(returning json: String) -> DefaultMapboxProvider {
        DefaultMapboxProvider(httpClient: StubHTTPClient(returning: json))
    }
}
