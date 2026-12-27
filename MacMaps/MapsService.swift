//
//  MapsService.swift
//  MacMaps
//
//  Created by Brad Leege on 12/24/26.
//

import CoreLocation

/// The app's maps API. Callers never see vendor URLs, keys or response types.
protocol MapsService {
    func searchLocations(matching query: String, using vendor: MapVendor) async throws -> [CLPlacemark]
}

struct DefaultMapsService: MapsService {

    private let appleMapsProvider: AppleMapsProvider
    private let googleMapsProvider: GoogleMapsProvider
    private let mapboxProvider: MapboxProvider

    init(appleMapsProvider: AppleMapsProvider = DefaultAppleMapsProvider(),
         googleMapsProvider: GoogleMapsProvider = DefaultGoogleMapsProvider(),
         mapboxProvider: MapboxProvider = DefaultMapboxProvider()) {
        self.appleMapsProvider = appleMapsProvider
        self.googleMapsProvider = googleMapsProvider
        self.mapboxProvider = mapboxProvider
    }

    func searchLocations(matching query: String, using vendor: MapVendor) async throws -> [CLPlacemark] {
        switch vendor {
        case .appleMaps:
            return try await appleMapsProvider.geocode(query)
        case .googleMaps:
            return try await googleMapsProvider.geocode(query)
        case .mapbox:
            return try await mapboxProvider.geocode(query)
        }
    }
}
