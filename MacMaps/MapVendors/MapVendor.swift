//
//  MapVendor.swift
//  MacMaps
//
//  Created by Brad Leege on 12/24/26.
//

enum MapVendor: String, CaseIterable, Identifiable {
    var id: Self { self }

    case appleMaps = "Apple Maps"
    case googleMaps = "Google Maps"
    case mapbox = "Mapbox"
}
