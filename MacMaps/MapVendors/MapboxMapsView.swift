//
//  MapboxMapsView.swift
//  MacMaps
//
//  Created by Brad Leege on 1/19/22.
//

import CoreLocation
import Logging
import MapboxMaps
import MapKit
import SwiftUI

private let logger = Logger(label: "MapboxMapsView")

struct MapboxMapsView: View {

    @Binding var region: MKCoordinateRegion
    var style: MapContentViewModel.MapboxStyles
    var placemark: CLPlacemark?
    var showsUserLocation: Bool

    @State private var viewport: Viewport = .styleDefault
    // The region the map last reported, so the binding update isn't pushed back into the map.
    @State private var reportedRegion: MKCoordinateRegion?

    var body: some View {
        MapReader { proxy in
            Map(viewport: $viewport) {
                if showsUserLocation {
                    Puck2D()
                }
                if let coordinate = placemark?.location?.coordinate {
                    MapViewAnnotation(coordinate: coordinate) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.largeTitle)
                            .foregroundStyle(.red)
                    }
                    .allowOverlap(true)
                }
            }
            .mapStyle(MapStyle(uri: style.styleURI))
            .onMapIdle { _ in
                guard let map = proxy.map else { return }
                let bounds = map.coordinateBounds(for: CameraOptions(cameraState: map.cameraState))
                let newRegion = MKCoordinateRegion(bounds)
                reportedRegion = newRegion
                region = newRegion
            }
            .onMapLoadingError { logger.error("Error loading Mapbox: \($0.message)") }
        }
        .onChange(of: region, initial: true) { _, newRegion in
            guard newRegion != reportedRegion else { return }
            viewport = .overview(geometry: newRegion.corners)
        }
    }

}

private extension MKCoordinateRegion {

    init(_ bounds: CoordinateBounds) {
        self.init(center: bounds.center,
                  span: MKCoordinateSpan(latitudeDelta: bounds.north - bounds.south,
                                         longitudeDelta: bounds.east - bounds.west))
    }

    var corners: MultiPoint {
        MultiPoint([
            CLLocationCoordinate2D(latitude: center.latitude - span.latitudeDelta / 2,
                                   longitude: center.longitude - span.longitudeDelta / 2),
            CLLocationCoordinate2D(latitude: center.latitude + span.latitudeDelta / 2,
                                   longitude: center.longitude + span.longitudeDelta / 2)
        ])
    }

}
