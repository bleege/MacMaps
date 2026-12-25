//
//  AppleMapsClientTests.swift
//  MacMapsTests
//
//  Created by Brad Leege on 12/24/26.
//

import CoreLocation
import MapKit
import Testing
@testable import MacMaps

struct AppleMapsClientTests {

    @Test func sendsTheQueryAndConvertsEveryMapItem() async throws {
        var sentQuery: String?
        let client = DefaultAppleMapsClient { request in
            sentQuery = request.naturalLanguageQuery
            return [makeMapItem(name: "Capitol", latitude: 43.0747, longitude: -89.3842),
                    makeMapItem(name: "Airport", latitude: 43.1399, longitude: -89.3375)]
        }

        let placemarks = try await client.geocode("Madison")

        #expect(sentQuery == "Madison")
        #expect(placemarks.map(\.name) == ["Capitol", "Airport"])
        #expect(placemarks.map { $0.location?.coordinate.latitude } == [43.0747, 43.1399])
        #expect(placemarks.map { $0.location?.coordinate.longitude } == [-89.3842, -89.3375])
    }

    @Test func passesSearchErrorsThrough() async {
        let client = DefaultAppleMapsClient { _ in throw MKError(.placemarkNotFound) }

        await #expect(throws: MKError.self) { try await client.geocode("Nowhere") }
    }

    private func makeMapItem(name: String, latitude: Double, longitude: Double) -> MKMapItem {
        let item = MKMapItem(location: CLLocation(latitude: latitude, longitude: longitude), address: nil)
        item.name = name
        return item
    }
}
