//
//  GoogleMapsView.swift
//  MacMaps
//
//  Created by Brad Leege on 2/1/22.
//

import Foundation
import SwiftUI
import WebKit
import CoreLocation
import MapKit

struct GoogleMapsView: NSViewRepresentable {

    @Binding var region: MKCoordinateRegion
    var style: MapContentViewModel.GoogleMapStyles
    var placemark: CLPlacemark?
    var showsUserLocation: Bool
    var userLocation: CLLocationCoordinate2D

    func makeCoordinator() -> Coordinator { Coordinator(loadedStyle: style, loadedRegion: region) }

    func makeNSView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.userContentController.add(context.coordinator, name: "map")
        let webView = WKWebView(frame: .zero, configuration: configuration)

        if let filePath = Bundle.main.path(forResource: "google-maps", ofType: "html"),
           let googleApiKey = Bundle.main.object(forInfoDictionaryKey: "GOOGLE_MAPS_KEY") as? String {
            do {
                let contentToLoad = try String(contentsOfFile: filePath)
                    .replacingOccurrences(of: "GOOGLE_MAPS_KEY", with: googleApiKey)
                    .replacingOccurrences(of: "GOOGLE_MAP_TYPE", with: style.styleURL)
                    .replacingOccurrences(of: "INITIAL_BOUNDS", with: region.jsBounds)
                webView.loadHTMLString(contentToLoad, baseURL: nil)
            } catch {
                print("Error loading Google Maps HTML: \(error)")
            }
        }

        return webView
    }

    func updateNSView(_ webView: WKWebView, context: Context) {
        context.coordinator.latest = self
        context.coordinator.apply(to: webView)
    }

}
