//
//  GoogleMapsProviderTests.swift
//  MacMapsTests
//
//  Created by Brad Leege on 12/24/26.
//

import CoreLocation
import Foundation
import Testing
@testable import MacMaps

struct GoogleMapsProviderTests {

    @Test func escapesReservedCharactersInTheQuery() async throws {
        let httpClient = MockHTTPClient(returning: #"{"results": [], "status": "ZERO_RESULTS"}"#)

        _ = try await DefaultGoogleMapsProvider(httpClient: httpClient).geocode("A&B/C? D")

        let url = try #require(httpClient.requestedURLs.first).absoluteString
        #expect(url.hasPrefix("https://maps.googleapis.com/maps/api/geocode/json?address=A%26B%2FC%3F%20D&key="))
    }

    @Test func returnsOnlyTheFirstResult() async throws {
        let placemarks = try await makeProvider(returning: """
            {"results": [
              {"formatted_address": "Madison, WI", "place_id": "1",
               "geometry": {"location": {"lat": 43.07, "lng": -89.38}}},
              {"formatted_address": "Madison, AL", "place_id": "2",
               "geometry": {"location": {"lat": 34.7, "lng": -86.75}}}
            ]}
            """).geocode("Madison")

        #expect(placemarks.count == 1)
        let coordinate = try #require(placemarks.first?.location?.coordinate)
        #expect(coordinate.latitude == 43.07)
        #expect(coordinate.longitude == -89.38)
    }

    @Test func returnsNothingWhenThereAreNoResults() async throws {
        let placemarks = try await makeProvider(returning: """
            {"results": [], "status": "ZERO_RESULTS"}
            """).geocode("Nowhere")

        #expect(placemarks.isEmpty)
    }

    @Test func throwsOnAnUnexpectedResponse() async {
        await #expect(throws: DecodingError.self) {
            try await makeProvider(returning: #"{"message": "Not Authorized"}"#).geocode("Madison")
        }
    }

    @Test func passesNetworkErrorsThrough() async {
        let httpClient = MockHTTPClient(result: .failure(URLError(.notConnectedToInternet)))
        let provider = DefaultGoogleMapsProvider(httpClient: httpClient)

        await #expect(throws: URLError(.notConnectedToInternet)) { try await provider.geocode("Madison") }
    }

    private func makeProvider(returning json: String) -> DefaultGoogleMapsProvider {
        DefaultGoogleMapsProvider(httpClient: MockHTTPClient(returning: json))
    }
}
