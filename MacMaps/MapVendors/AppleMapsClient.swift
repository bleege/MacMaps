//
//  AppleMapsClient.swift
//  MacMaps
//
//  Created by Brad Leege on 12/24/26.
//

import Contacts
import CoreLocation
import Intents
import MapKit

protocol AppleMapsClient {
    func geocode(_ query: String) async throws -> [CLPlacemark]
}

struct DefaultAppleMapsClient: AppleMapsClient {

    func geocode(_ query: String) async throws -> [CLPlacemark] {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query

        // The rest of the app works with CLPlacemark, so convert the map items' name and location.
        return try await MKLocalSearch(request: request).start().mapItems.map {
            CLPlacemark(location: $0.location, name: $0.name, postalAddress: nil)
        }
    }
}
