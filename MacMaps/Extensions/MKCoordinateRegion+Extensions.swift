//
//  MKCoordinateRegion+Extensions.swift
//  MacMaps
//
//  Created by Brad Leege on 12/20/26.
//

import Foundation
import MapKit

extension MKCoordinateRegion: @retroactive Equatable {
    public static func == (lhs: MKCoordinateRegion, rhs: MKCoordinateRegion) -> Bool {
        lhs.center.latitude == rhs.center.latitude
            && lhs.center.longitude == rhs.center.longitude
            && lhs.span.latitudeDelta == rhs.span.latitudeDelta
            && lhs.span.longitudeDelta == rhs.span.longitudeDelta
    }
}

extension MKCoordinateRegion {

    /// Bounds as the map pages report them in their 'region' messages.
    init?(bounds message: [String: Any]) {
        guard let north = message["north"] as? Double,
              let south = message["south"] as? Double,
              let east = message["east"] as? Double,
              let west = message["west"] as? Double else { return nil }
        self.init(center: CLLocationCoordinate2D(latitude: (north + south) / 2, longitude: (east + west) / 2),
                  span: MKCoordinateSpan(latitudeDelta: north - south, longitudeDelta: east - west))
    }

    /// "north, south, east, west": the arguments of the map pages' toBounds and setBounds.
    var jsBounds: String {
        "\(center.latitude + span.latitudeDelta / 2), \(center.latitude - span.latitudeDelta / 2), "
            + "\(center.longitude + span.longitudeDelta / 2), \(center.longitude - span.longitudeDelta / 2)"
    }

}
