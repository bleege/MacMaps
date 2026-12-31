//
//  AppleMapsViewModel.swift
//  MacMaps
//
//  Created by Brad Leege on 12/5/21.
//

import CoreLocation
import MapboxMaps
import MapKit
import SwiftUI
import Logging

private let logger = Logger(label: "MapContentViewModel")

@Observable
class MapContentViewModel {
    
    enum AppleMapTypes: String, CaseIterable, Identifiable {
        var id: Self { self }

        case standard = "Standard"
        case satellite = "Satellite"
        case hybrid = "Hybrid"
        case satelliteFlyover = "Satellite Flyover"
        case hybridFlyover = "Hybrid Flyover"
        case mutedStandard = "Muted Standard"
        
        var type: MKMapType {
            switch self {
            case .standard:
                return .standard
            case .satellite:
                return .satellite
            case .hybrid:
                return .hybrid
            case .satelliteFlyover:
                return .satelliteFlyover
            case .hybridFlyover:
                return .hybridFlyover
            case .mutedStandard:
                return .mutedStandard
            }
        }
        
    }
    
    enum MapboxStyles: String, CaseIterable, Identifiable {
        var id: Self { self }
        
        case standard = "Standard"
        case streets = "Streets"
        case outdoors = "Outdoors"
        case light = "Light"
        case dark = "Dark"
        case satellite = "Satellite"
        case satelliteStreets = "Satellite Streets"
        case navigationDay = "Navigation Day"
        case navigationNight = "Navigation Night"
        
        var styleURI: StyleURI {
            switch self {
            case .standard:
                return StyleURI(rawValue: "mapbox://styles/mapbox/standard")!
            case .streets:
                return StyleURI(rawValue: "mapbox://styles/mapbox/streets-v11")!
            case .outdoors:
                return StyleURI(rawValue: "mapbox://styles/mapbox/outdoors-v11")!
            case .light:
                return StyleURI(rawValue: "mapbox://styles/mapbox/light-v10")!
            case .dark:
                return StyleURI(rawValue: "mapbox://styles/mapbox/dark-v10")!
            case .satellite:
                return StyleURI(rawValue: "mapbox://styles/mapbox/satellite-v9")!
            case .satelliteStreets:
                return StyleURI(rawValue: "mapbox://styles/mapbox/satellite-streets-v11")!
            case .navigationDay:
                return StyleURI(rawValue: "mapbox://styles/mapbox/navigation-day-v1")!
            case .navigationNight:
                return StyleURI(rawValue: "mapbox://styles/mapbox/navigation-night-v1")!
            }
        }
    }
    
    enum GoogleMapStyles: String, CaseIterable, Identifiable {
        var id: Self { self }
        
        case roadmap = "Road Map"
        case satellite = "Satellite"
        case hybrid = "Hybrid"
        case terrain = "Terrain"
        
        var styleURL: String {
            switch self {
            case .roadmap:
                return "roadmap"
            case .satellite:
                return "satellite"
            case .hybrid:
                return "hybrid"
            case .terrain:
                return "terrain"
            }
        }
        
    }
    
    var mapVendor: MapVendor = .mapbox

    /// The camera, shared by every vendor's map so switching vendors only changes the base map.
    var mapRegion = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: 43.07472, longitude: -89.38421),
                                       span: MKCoordinateSpan(latitudeDelta: 0.5, longitudeDelta: 0.5))

    var selectedAppleMapType = MKMapType.standard

    var selectedMapboxMapStyle: MapboxStyles = .streets

    var selectedGoogleMapStyle: GoogleMapStyles = .roadmap

    var locationButtonImageName = "location.fill"

    var showUserLocation = true

    /// Last known user location; kept apart from mapRegion, which is the camera shared by all vendors.
    var userLocation = CLLocationCoordinate2D(latitude: 43.07472, longitude: -89.38421)

    var searchQuery = ""

    var searchSuggestions = [CLPlacemark]()

    var searchResultPlacemark: CLPlacemark?

    private let mapsService: MapsService

    init(mapsService: MapsService = DefaultMapsService()) {
        self.mapsService = mapsService

        Task { [weak self] in
            self?.observeLocationState()
        }
    }

    private func observeLocationState() {
        // Only read inside the tracking closure: touching mapRegion there would make every pan re-run this and snap back.
        let (coordinate, isMonitoring) = withObservationTracking {
            (LocationManager.shared.currentCoordinate, LocationManager.shared.isMonitoringLocation)
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                self?.observeLocationState()
            }
        }
        if coordinate != userLocation {
            userLocation = coordinate
            mapRegion.center = coordinate
        }
        locationButtonImageName = isMonitoring ? "location.fill" : "location.slash.fill"
        showUserLocation = isMonitoring
    }

    private func showSearchResults(_ placemarks: [CLPlacemark]) {
        searchSuggestions = placemarks.count > 1 ? placemarks : []
        if placemarks.count == 1 {
            showSearchResult(placemarks[0])
        }
    }

    private func showSearchResult(_ placemark: CLPlacemark) {
        searchResultPlacemark = placemark
        if let coordinate = placemark.location?.coordinate {
            mapRegion = MKCoordinateRegion(center: coordinate, latitudinalMeters: 100000, longitudinalMeters: 100000)
        }
    }
    
    func toggleLocationMonitoring() {
        if LocationManager.shared.isMonitoringLocation {
            LocationManager.shared.stopLocationMonitoring()
        } else {
            LocationManager.shared.startLocationMonitoring()
        }
    }

    func searchForLocation() {
        
        if searchQuery.isEmpty { return }
        
        logger.debug("searchQuery = \(searchQuery)")

        let query = searchQuery
        let vendor = mapVendor

        Task { [weak self, mapsService] in
            do {
                let placemarks = try await mapsService.searchLocations(matching: query, using: vendor)
                logger.debug("placemark(s) found = \(placemarks)")
                self?.showSearchResults(placemarks)
            } catch {
                logger.error("Error searching: \(error)")
            }
        }
    }
}
