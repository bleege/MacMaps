//
//  MapboxProvider.swift
//  MacMaps
//
//  Created by Brad Leege on 12/24/26.
//

import Contacts
import CoreLocation
import GeoJSON
import Intents

protocol MapboxProvider {
    func geocode(_ query: String) async throws -> [CLPlacemark]
}

struct DefaultMapboxProvider: MapboxProvider {

    private let accessToken = Bundle.main.object(forInfoDictionaryKey: "MAPBOX_ACCESS_TOKEN") as? String ?? ""

    private let httpClient: HTTPClient

    init(httpClient: HTTPClient = DefaultHTTPClient()) {
        self.httpClient = httpClient
    }

    func geocode(_ query: String) async throws -> [CLPlacemark] {
        // The query is a path segment, so "/" and "?" must be escaped too.
        guard let search = query.addingPercentEncoding(withAllowedCharacters: .alphanumerics),
              let url = URL(string: "https://api.mapbox.com/geocoding/v5/mapbox.places/\(search).json?access_token=\(accessToken)")
        else { return [] }

        let data = try await httpClient.data(from: url)
        let response = try JSONDecoder().decode(FeatureCollection.self, from: data)
        guard case .point(let point)? = response.features.first?.geometry else { return [] }

        let location = CLLocation(latitude: point.coordinates.latitude, longitude: point.coordinates.longitude)
        return [CLPlacemark(location: location, name: nil, postalAddress: nil)]
    }
}
