//
//  MapboxMapsViewTests.swift
//  MacMapsTests
//
//  Created by Brad Leege on 1/2/27.
//

import CoreLocation
import MapboxMaps
import MapKit
import Testing
@testable import MacMaps

struct MapboxMapsViewTests {

    @Test func convertsMapboxBoundsToARegion() {
        let bounds = CoordinateBounds(southwest: CLLocationCoordinate2D(latitude: 42, longitude: -90),
                                      northeast: CLLocationCoordinate2D(latitude: 44, longitude: -87))

        let region = MKCoordinateRegion(bounds)

        #expect(region.center.latitude == 43)
        #expect(region.center.longitude == -88.5)
        #expect(region.span.latitudeDelta == 2)
        #expect(region.span.longitudeDelta == 3)
    }

    @Test func convertsARegionToItsSouthwestAndNortheastCorners() {
        let region = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: 43, longitude: -88.5),
                                        span: MKCoordinateSpan(latitudeDelta: 2, longitudeDelta: 3))

        #expect(region.corners.coordinates.map(\.latitude) == [42, 44])
        #expect(region.corners.coordinates.map(\.longitude) == [-90, -87])
    }

    // styleURI force unwraps, so a malformed style crashes here instead of when someone picks it.
    @Test(arguments: MapContentViewModel.MapboxStyles.allCases)
    func everyStyleHasAMapboxURI(style: MapContentViewModel.MapboxStyles) {
        #expect(style.styleURI.rawValue.hasPrefix("mapbox://styles/mapbox/"))
    }
}
