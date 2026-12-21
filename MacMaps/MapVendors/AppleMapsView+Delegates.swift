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
        private let marker = MKPointAnnotation()

        /// Pushes only the values that changed since the last update into the map.
        func apply(_ new: AppleMapsView, to mapView: MKMapView) {
            if new.region != applied?.region {
                mapView.region = new.region
            }
            if new.mapType != applied?.mapType {
                mapView.mapType = new.mapType
            }
            if new.showsUserLocation != applied?.showsUserLocation {
                mapView.showsUserLocation = new.showsUserLocation
            }
            if new.placemark !== applied?.placemark {
                if let coordinate = new.placemark?.location?.coordinate {
                    showMarker(at: coordinate, on: mapView)
                } else {
                    mapView.removeAnnotation(marker)
                }
            }
            applied = new
        }

        private func showMarker(at coordinate: CLLocationCoordinate2D, on mapView: MKMapView) {
            mapView.removeAnnotations(mapView.annotations.filter { !($0 is MKUserLocation) })
            marker.coordinate = coordinate
            mapView.addAnnotation(marker)
            mapView.setRegion(MKCoordinateRegion(center: coordinate,
                                                 latitudinalMeters: 100000,
                                                 longitudinalMeters: 100000), animated: true)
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

    }

}
