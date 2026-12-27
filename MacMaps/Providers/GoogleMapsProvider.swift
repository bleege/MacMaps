//
//  GoogleMapsProvider.swift
//  MacMaps
//
//  Created by Brad Leege on 12/24/26.
//

import Contacts
import CoreLocation
import Intents

protocol GoogleMapsProvider {
    func geocode(_ query: String) async throws -> [CLPlacemark]
}

struct DefaultGoogleMapsProvider: GoogleMapsProvider {

    private let apiKey = Bundle.main.object(forInfoDictionaryKey: "GOOGLE_MAPS_KEY") as? String ?? ""

    private let httpClient: HTTPClient

    init(httpClient: HTTPClient = DefaultHTTPClient()) {
        self.httpClient = httpClient
    }

    func geocode(_ query: String) async throws -> [CLPlacemark] {
        // .urlQueryAllowed would leave "&" unescaped and cut the address short.
        guard let address = query.addingPercentEncoding(withAllowedCharacters: .alphanumerics),
              let url = URL(string: "https://maps.googleapis.com/maps/api/geocode/json?address=\(address)&key=\(apiKey)")
        else { return [] }

        let data = try await httpClient.data(from: url)
        let response = try JSONDecoder().decode(GoogleMapsGeocodingResponse.self, from: data)
        guard let coordinate = response.results.first?.geometry.location else { return [] }

        let location = CLLocation(latitude: coordinate.lat, longitude: coordinate.lng)
        return [CLPlacemark(location: location, name: nil, postalAddress: nil)]
    }
}
