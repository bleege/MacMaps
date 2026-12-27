//
//  MapsServiceTests.swift
//  MacMapsTests
//
//  Created by Brad Leege on 12/24/26.
//

import Contacts
import CoreLocation
import Intents
import Testing
@testable import MacMaps

struct MapsServiceTests {

    @Test(arguments: MapVendor.allCases)
    func searchUsesOnlyTheSelectedVendorsProvider(vendor: MapVendor) async throws {
        let providers = Dictionary(uniqueKeysWithValues: MapVendor.allCases.map {
            ($0, StubProvider(result: .success([makePlacemark(name: $0.rawValue)])))
        })

        let placemarks = try await makeService(providers).searchLocations(matching: "Madison", using: vendor)

        #expect(placemarks.map(\.name) == [vendor.rawValue])
        for (providerVendor, provider) in providers {
            #expect(provider.queries == (providerVendor == vendor ? ["Madison"] : []))
        }
    }

    @Test(arguments: MapVendor.allCases)
    func searchPassesProviderErrorsThrough(vendor: MapVendor) async {
        let providers = Dictionary(uniqueKeysWithValues: MapVendor.allCases.map {
            ($0, StubProvider(result: .failure(URLError(.notConnectedToInternet))))
        })

        await #expect(throws: URLError(.notConnectedToInternet)) {
            try await makeService(providers).searchLocations(matching: "Madison", using: vendor)
        }
    }

    private func makeService(_ providers: [MapVendor: StubProvider]) -> DefaultMapsService {
        DefaultMapsService(appleMapsProvider: providers[.appleMaps]!,
                           googleMapsProvider: providers[.googleMaps]!,
                           mapboxProvider: providers[.mapbox]!)
    }

    private func makePlacemark(name: String) -> CLPlacemark {
        CLPlacemark(location: CLLocation(latitude: 43, longitude: -89), name: name, postalAddress: nil)
    }
}

private final class StubProvider: AppleMapsProvider, GoogleMapsProvider, MapboxProvider {
    private(set) var queries = [String]()
    private let result: Result<[CLPlacemark], Error>

    init(result: Result<[CLPlacemark], Error>) {
        self.result = result
    }

    func geocode(_ query: String) async throws -> [CLPlacemark] {
        queries.append(query)
        return try result.get()
    }
}
