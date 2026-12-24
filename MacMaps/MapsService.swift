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

    private let appleMapsClient: AppleMapsClient
    private let googleMapsClient: GoogleMapsClient
    private let mapboxClient: MapboxClient

    init(appleMapsClient: AppleMapsClient = DefaultAppleMapsClient(),
         googleMapsClient: GoogleMapsClient = DefaultGoogleMapsClient(),
         mapboxClient: MapboxClient = DefaultMapboxClient()) {
        self.appleMapsClient = appleMapsClient
        self.googleMapsClient = googleMapsClient
        self.mapboxClient = mapboxClient
    }

    func searchLocations(matching query: String, using vendor: MapVendor) async throws -> [CLPlacemark] {
        switch vendor {
        case .appleMaps:
            return try await appleMapsClient.geocode(query)
        case .googleMaps:
            return try await googleMapsClient.geocode(query)
        case .mapbox:
            return try await mapboxClient.geocode(query)
        }
    }
}
