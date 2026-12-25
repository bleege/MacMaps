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
    func searchUsesOnlyTheSelectedVendorsClient(vendor: MapVendor) async throws {
        let clients = Dictionary(uniqueKeysWithValues: MapVendor.allCases.map {
            ($0, StubClient(result: .success([makePlacemark(name: $0.rawValue)])))
        })

        let placemarks = try await makeService(clients).searchLocations(matching: "Madison", using: vendor)

        #expect(placemarks.map(\.name) == [vendor.rawValue])
        for (clientVendor, client) in clients {
            #expect(client.queries == (clientVendor == vendor ? ["Madison"] : []))
        }
    }

    @Test(arguments: MapVendor.allCases)
    func searchPassesClientErrorsThrough(vendor: MapVendor) async {
        let clients = Dictionary(uniqueKeysWithValues: MapVendor.allCases.map {
            ($0, StubClient(result: .failure(URLError(.notConnectedToInternet))))
        })

        await #expect(throws: URLError(.notConnectedToInternet)) {
            try await makeService(clients).searchLocations(matching: "Madison", using: vendor)
        }
    }

    private func makeService(_ clients: [MapVendor: StubClient]) -> DefaultMapsService {
        DefaultMapsService(appleMapsClient: clients[.appleMaps]!,
                           googleMapsClient: clients[.googleMaps]!,
                           mapboxClient: clients[.mapbox]!)
    }

    private func makePlacemark(name: String) -> CLPlacemark {
        CLPlacemark(location: CLLocation(latitude: 43, longitude: -89), name: name, postalAddress: nil)
    }
}

private final class StubClient: AppleMapsClient, GoogleMapsClient, MapboxClient {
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
