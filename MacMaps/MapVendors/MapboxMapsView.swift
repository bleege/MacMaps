//
//  MapboxMapsView.swift
//  MacMaps
//
//  Created by Brad Leege on 1/19/22.
//

import Foundation
import SwiftUI
import WebKit
import CoreLocation
import MapKit

struct MapboxMapsView: NSViewRepresentable {

    @Binding var region: MKCoordinateRegion
    var style: MapContentViewModel.MapboxStyles
    var placemark: CLPlacemark?
    var showsUserLocation: Bool
    var userLocation: CLLocationCoordinate2D

    func makeCoordinator() -> Coordinator { Coordinator(loadedStyle: style, loadedRegion: region) }

    func makeNSView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.userContentController.add(context.coordinator, name: "map")
        let webView = WKWebView(frame: .zero, configuration: configuration)

        if let filePath = Bundle.main.path(forResource: "mapbox", ofType: "html"),
           let mapboxAccessToken = Bundle.main.object(forInfoDictionaryKey: "MAPBOX_ACCESS_TOKEN") as? String {
            do {
                let contentToLoad = try String(contentsOfFile: filePath)
                    .replacingOccurrences(of: "MAPBOX_ACCESS_TOKEN", with: mapboxAccessToken)
                    .replacingOccurrences(of: "MAPBOX_STYLE_URL", with: style.styleURL)
                    .replacingOccurrences(of: "INITIAL_BOUNDS", with: region.jsBounds)
                webView.loadHTMLString(contentToLoad, baseURL: nil)
            } catch {
                print("Error loading Mapbox HTML: \(error)")
            }
        }

        return webView
    }

    func updateNSView(_ webView: WKWebView, context: Context) {
        context.coordinator.latest = self
        context.coordinator.apply(to: webView)
    }

}
