//
//  AppleMapsView.swift
//  MacMaps
//
//  Created by Brad Leege on 12/11/21.
//

import SwiftUI
import MapKit
import CoreLocation

struct AppleMapsView: NSViewRepresentable {

    @Binding var region: MKCoordinateRegion
    var mapType: MKMapType
    var placemark: CLPlacemark?
    var showsUserLocation: Bool

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        return mapView
    }

    func updateNSView(_ mapView: MKMapView, context: Context) {
        context.coordinator.apply(self, to: mapView)
    }

}
