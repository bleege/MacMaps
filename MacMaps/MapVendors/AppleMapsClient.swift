//
//  AppleMapsClient.swift
//  MacMaps
//
//  Created by Brad Leege on 12/24/26.
//

import Contacts
import CoreLocation
import Intents

protocol AppleMapsClient {
    func geocode(_ query: String) async throws -> [CLPlacemark]
}

struct DefaultAppleMapsClient: AppleMapsClient {

    private let search: AppleMapsSearch

    init(search: AppleMapsSearch = DefaultAppleMapsSearch()) {
        self.search = search
    }

    func geocode(_ query: String) async throws -> [CLPlacemark] {
        try await search.results(for: query).map {
            CLPlacemark(location: CLLocation(latitude: $0.latitude, longitude: $0.longitude),
                        name: $0.name,
                        postalAddress: nil)
        }
    }
}
