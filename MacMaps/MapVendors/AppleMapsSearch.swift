//
//  AppleMapsSearch.swift
//  MacMaps
//
//  Created by Brad Leege on 12/25/26.
//

import MapKit

struct AppleMapsSearchResult {
    let name: String?
    let latitude: Double
    let longitude: Double
}

/// Searches Apple Maps without exposing MapKit.
protocol AppleMapsSearch {
    func results(for query: String) async throws -> [AppleMapsSearchResult]
}

struct DefaultAppleMapsSearch: AppleMapsSearch {

    func results(for query: String) async throws -> [AppleMapsSearchResult] {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query

        return try await MKLocalSearch(request: request).start().mapItems.map {
            AppleMapsSearchResult(name: $0.name,
                                  latitude: $0.location.coordinate.latitude,
                                  longitude: $0.location.coordinate.longitude)
        }
    }
}
