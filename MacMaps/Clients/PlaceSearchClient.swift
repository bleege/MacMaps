//
//  PlaceSearchClient.swift
//  MacMaps
//
//  Created by Brad Leege on 12/25/26.
//

import MapKit

struct PlaceSearchResult {
    let name: String?
    let latitude: Double
    let longitude: Double
}

/// Searches for places without exposing MapKit.
protocol PlaceSearchClient {
    func results(for query: String) async throws -> [PlaceSearchResult]
}

struct DefaultPlaceSearchClient: PlaceSearchClient {

    func results(for query: String) async throws -> [PlaceSearchResult] {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query

        return try await MKLocalSearch(request: request).start().mapItems.map {
            PlaceSearchResult(name: $0.name,
                              latitude: $0.location.coordinate.latitude,
                              longitude: $0.location.coordinate.longitude)
        }
    }
}
