//
//  AppleMapsViewModel.swift
//  MacMaps
//
//  Created by Brad Leege on 12/5/21.
//

import Combine
import CoreLocation
import MapKit
import GeoJSON
import Intents
import Contacts
import SwiftUI
import Logging

private let logger = Logger(label: "MapContentViewModel")

@Observable
class MapContentViewModel {
    
    enum MapVendor: String, CaseIterable, Identifiable {
        var id: Self { self }
        
        case appleMaps = "Apple Maps"
        case googleMaps = "Google Maps"
        case mapbox = "Mapbox"
    }
        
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
        
        var styleURL: String {
            switch self {
            case .standard:
                return "mapbox://styles/mapbox/standard"
            case .streets:
                return "mapbox://styles/mapbox/streets-v11"
            case .outdoors:
                return "mapbox://styles/mapbox/outdoors-v11"
            case .light:
                return "mapbox://styles/mapbox/light-v10"
            case .dark:
                return "mapbox://styles/mapbox/dark-v10"
            case .satellite:
                return "mapbox://styles/mapbox/satellite-v9"
            case .satelliteStreets:
                return "mapbox://styles/mapbox/satellite-streets-v11"
            case .navigationDay:
                return "mapbox://styles/mapbox/navigation-day-v1"
            case .navigationNight:
                return "mapbox://styles/mapbox/navigation-night-v1"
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

    private var cancellables = Set<AnyCancellable>()
    
    private let googleMapsKey: String
    private let mapboxAccessToken: String
    
    init() {
        googleMapsKey = Bundle.main.object(forInfoDictionaryKey: "GOOGLE_MAPS_KEY") as? String ?? ""
        mapboxAccessToken = Bundle.main.object(forInfoDictionaryKey: "MAPBOX_ACCESS_TOKEN") as? String ?? ""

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
        
        if mapVendor == .appleMaps {

            let request = MKLocalSearch.Request()
            request.naturalLanguageQuery = searchQuery

            Task { @MainActor [weak self] in
                let mapItems: [MKMapItem]
                do {
                    mapItems = try await MKLocalSearch(request: request).start().mapItems
                } catch {
                    logger.error("Error searching: \(error)")
                    return
                }

                // The rest of the view model works with CLPlacemark, so convert the map items' name and location.
                let placemarks = mapItems.map {
                    CLPlacemark(location: $0.location, name: $0.name, postalAddress: nil)
                }

                logger.debug("placemark(s) found = \(placemarks)")
                self?.searchSuggestions.removeAll()
                if placemarks.count > 1 {
                    self?.searchSuggestions.append(contentsOf: placemarks)
                    return
                }

                if let placemark = placemarks.first {
                    self?.showSearchResult(placemark)
                }
            }
        } else if mapVendor == .mapbox {
                        
            guard let fileName = searchQuery.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
                return
            }
            let urlString = "https://api.mapbox.com/geocoding/v5/mapbox.places/\(fileName).json?access_token=\(mapboxAccessToken)"
                        
            guard let url = URL(string: urlString) else { return }
            
            URLSession.shared.dataTaskPublisher(for: url)
                .tryMap {
                    return $0.data
                }
                .decode(type: FeatureCollection.self, decoder: JSONDecoder())
                .receive(on: DispatchQueue.main)
                .sink(receiveCompletion: { _ in
                    logger.debug("Received completion for Mapbox Geocode Request")
                }, receiveValue: { [weak self] featureCollection in
                    logger.debug("Received featureCollection from Geocode Search")
                    
                    if let feature = featureCollection.features.first, let geometry = feature.geometry {
                        switch geometry {
                        case .point(let point):
                            let location = CLLocation(latitude: point.coordinates.latitude,
                                                      longitude: point.coordinates.longitude)
                            let placemark = CLPlacemark(location: location,
                                                        name: nil,
                                                        postalAddress: nil)
                            self?.showSearchResult(placemark)
                        default:
                            return
                        }
                    }
                })
                .store(in: &cancellables)
            
        } else if mapVendor == .googleMaps {
            
            guard let address = searchQuery.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
                return
            }
            let urlString = "https://maps.googleapis.com/maps/api/geocode/json?address=\(address)&key=\(googleMapsKey)"
                        
            guard let url = URL(string: urlString) else { return }

            URLSession.shared.dataTaskPublisher(for: url)
                .tryMap {
                    return $0.data
                }
                .decode(type: GoogleMapsGeocodingResponse.self, decoder: JSONDecoder())
                .receive(on: DispatchQueue.main)
                .sink(receiveCompletion: { complete in
                    logger.debug("Received completion for Google Geocode Request: \(complete)")
                }, receiveValue: { [weak self] json in
                    let feature = json.results[0].geometry
                    let location = CLLocation(latitude: feature.location.lat, longitude: feature.location.lng)
                    let placemark = CLPlacemark(location: location,
                                                name: nil,
                                                postalAddress: nil)
                    self?.showSearchResult(placemark)
                })
                .store(in: &cancellables)
        }
        
    }
}
