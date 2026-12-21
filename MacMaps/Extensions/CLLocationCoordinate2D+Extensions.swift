//
//  CLLocationCoordinate2D+Extensions.swift
//  MacMaps
//
//  Created by Brad Leege on 12/20/26.
//

import Foundation
import MapKit

extension CLLocationCoordinate2D: @retroactive Equatable {
    public static func == (lhs: CLLocationCoordinate2D, rhs: CLLocationCoordinate2D) -> Bool {
        lhs.latitude == rhs.latitude && lhs.longitude == rhs.longitude
    }
}
