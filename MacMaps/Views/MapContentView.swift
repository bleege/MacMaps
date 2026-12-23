//
//  AppleMapsView.swift
//  MacMaps
//
//  Created by Brad Leege on 12/5/21.
//

import MapKit
import SwiftUI
import Logging

private let logger = Logger(label: "MapContentView")

struct MapContentView: View {

    @State
    private var viewModel = MapContentViewModel()
    
    @Environment(\.isSearching) private var isSearching: Bool
    
    var body: some View {
        mapContent
            .toolbar {
                toolbarContent(Bindable(viewModel))
            }
            .searchable(text: $viewModel.searchQuery,
                        prompt: "Search...",
                        suggestions: {
                ForEach(viewModel.searchSuggestions, id: \.self) { suggestion in
                    Text(suggestion.name ?? "")
                        .searchCompletion(suggestion.name ?? "")
                }
            })
            .onSubmit(of: .search) {
                viewModel.searchForLocation()
            }
            .onChange(of: viewModel.searchQuery) { _, newValue in
                if newValue.isEmpty && !isSearching {
                    logger.debug("Search is cancelled")
                    viewModel.searchResultPlacemark = nil
                }
            }
    }

    @ViewBuilder
    private var mapContent: some View {
        switch viewModel.mapVendor {
        case .appleMaps:
            AppleMapsView(region: $viewModel.mapRegion,
                          mapType: viewModel.selectedAppleMapType,
                          placemark: viewModel.searchResultPlacemark,
                          showsUserLocation: viewModel.showUserLocation)
        case .mapbox:
            MapboxMapsView(region: $viewModel.mapRegion,
                           style: viewModel.selectedMapboxMapStyle,
                           placemark: viewModel.searchResultPlacemark,
                           showsUserLocation: viewModel.showUserLocation,
                           userLocation: viewModel.userLocation)
        case .googleMaps:
            GoogleMapsView(region: $viewModel.mapRegion,
                           style: viewModel.selectedGoogleMapStyle,
                           placemark: viewModel.searchResultPlacemark,
                           showsUserLocation: viewModel.showUserLocation,
                           userLocation: viewModel.userLocation)
        }
    }

    @ToolbarContentBuilder
    private func toolbarContent(_ bindable: Bindable<MapContentViewModel>) -> some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Picker("Map Vendor", selection: bindable.mapVendor) {
                ForEach(MapContentViewModel.MapVendor.allCases, id: \.rawValue) { vendor in
                    Text(vendor.rawValue).tag(vendor)
                }
            }
        }
        ToolbarItem(placement: .primaryAction) {
            switch viewModel.mapVendor {
            case .appleMaps:
                Picker("Apple Styles", selection: bindable.selectedAppleMapType) {
                    ForEach(MapContentViewModel.AppleMapTypes.allCases) { mapType in
                        Text(mapType.rawValue).tag(mapType.type)
                    }
                }
            case .mapbox:
                Picker("Mapbox Styles", selection: bindable.selectedMapboxMapStyle) {
                    ForEach(MapContentViewModel.MapboxStyles.allCases) { mapStyle in
                        Text(mapStyle.rawValue).tag(mapStyle)
                    }
                }
            case .googleMaps:
                Picker("Google Styles", selection: bindable.selectedGoogleMapStyle) {
                    ForEach(MapContentViewModel.GoogleMapStyles.allCases) { mapStyle in
                        Text(mapStyle.rawValue).tag(mapStyle)
                    }
                }
            }
        }
        ToolbarItem(placement: .primaryAction) {
            Button {
                viewModel.toggleLocationMonitoring()
            } label: {
                Image(systemName: viewModel.locationButtonImageName)
            }
        }
    }

}

#Preview {
    MapContentView()
}
