//
//  AppleMapsProvider.swift
//  MacMaps
//
//  Created by Brad Leege on 12/24/26.
//

import Contacts
import CoreLocation
import Intents

protocol AppleMapsProvider {
    func geocode(_ query: String) async throws -> [CLPlacemark]
}

struct DefaultAppleMapsProvider: AppleMapsProvider {

    private let searchClient: PlaceSearchClient

    init(searchClient: PlaceSearchClient = DefaultPlaceSearchClient()) {
        self.searchClient = searchClient
    }

    func geocode(_ query: String) async throws -> [CLPlacemark] {
        try await searchClient.results(for: query).map {
            CLPlacemark(location: CLLocation(latitude: $0.latitude, longitude: $0.longitude),
                        name: $0.name,
                        postalAddress: nil)
        }
    }
}
