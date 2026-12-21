//
//  AppleMapsView+Delegates.swift
//  MacMaps
//
//  Created by Brad Leege on 1/16/22.
//

import Foundation
import MapKit

extension AppleMapsView {

    final class Coordinator: NSObject, MKMapViewDelegate {

        private var applied: AppleMapsView?
        // Kept separately: `region` is a Binding, so applied.region would read the live value, not what was applied.
        private var appliedRegion: MKCoordinateRegion?
        private let marker = MKPointAnnotation()

        /// Pushes only the values that changed since the last update into the map.
        func apply(_ new: AppleMapsView, to mapView: MKMapView) {
            if new.region != appliedRegion {
                appliedRegion = new.region
                mapView.region = new.region
            }
            if new.mapType != applied?.mapType {
                mapView.mapType = new.mapType
            }
            if new.showsUserLocation != applied?.showsUserLocation {
                mapView.showsUserLocation = new.showsUserLocation
            }
            if new.placemark !== applied?.placemark {
                mapView.removeAnnotation(marker)
                if let coordinate = new.placemark?.location?.coordinate {
                    marker.coordinate = coordinate
                    mapView.addAnnotation(marker)
                }
            }
            applied = new
        }

        // MARK: - MKMapViewDelegate

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if annotation is MKUserLocation {
                return nil
            }

            var pin = mapView.dequeueReusableAnnotationView(withIdentifier: "Pin")

            if pin == nil {
                pin = MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: "Pin")
            }
            pin?.displayPriority = .required

            return pin
        }

        func mapView(_ mapView: MKMapView, regionDidChangeAnimated animated: Bool) {
            guard let applied else { return }
            // Record it as applied first so the binding update doesn't push the region back into the map.
            let region = mapView.region
            appliedRegion = region
            DispatchQueue.main.async { applied.region = region } // may be called mid view update
        }

    }

}
