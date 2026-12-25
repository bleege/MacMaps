//
//  GoogleMapsClient.swift
//  MacMaps
//
//  Created by Brad Leege on 12/24/26.
//

import Contacts
import CoreLocation
import Intents

protocol GoogleMapsClient {
    func geocode(_ query: String) async throws -> [CLPlacemark]
}

struct DefaultGoogleMapsClient: GoogleMapsClient {

    private let apiKey = Bundle.main.object(forInfoDictionaryKey: "GOOGLE_MAPS_KEY") as? String ?? ""

    private let fetch: (URL) async throws -> (Data, URLResponse)

    init(fetch: @escaping (URL) async throws -> (Data, URLResponse) = { try await URLSession.shared.data(from: $0) }) {
        self.fetch = fetch
    }

    func geocode(_ query: String) async throws -> [CLPlacemark] {
        // .urlQueryAllowed would leave "&" unescaped and cut the address short.
        guard let address = query.addingPercentEncoding(withAllowedCharacters: .alphanumerics),
              let url = URL(string: "https://maps.googleapis.com/maps/api/geocode/json?address=\(address)&key=\(apiKey)")
        else { return [] }

        let (data, _) = try await fetch(url)
        let response = try JSONDecoder().decode(GoogleMapsGeocodingResponse.self, from: data)
        guard let coordinate = response.results.first?.geometry.location else { return [] }

        let location = CLLocation(latitude: coordinate.lat, longitude: coordinate.lng)
        return [CLPlacemark(location: location, name: nil, postalAddress: nil)]
    }
}
