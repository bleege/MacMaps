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
import Logging

private let logger = Logger(label: "GoogleMapsView")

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
                logger.error("Error loading Google Maps HTML: \(error)")
            }
        }

        return webView
    }

    func updateNSView(_ webView: WKWebView, context: Context) {
        context.coordinator.latest = self
        context.coordinator.apply(to: webView)
    }

}

extension GoogleMapsView {

    final class Coordinator: NSObject, WKScriptMessageHandler {

        var latest: GoogleMapsView?
        private var applied: GoogleMapsView?
        // Kept separately: `region` is a Binding, so applied.region would read the live value, not what was applied.
        private var appliedRegion: MKCoordinateRegion
        private let loadedStyle: MapContentViewModel.GoogleMapStyles
        private var isLoaded = false

        init(loadedStyle: MapContentViewModel.GoogleMapStyles, loadedRegion: MKCoordinateRegion) {
            self.loadedStyle = loadedStyle
            self.appliedRegion = loadedRegion
        }

        /// Pushes only the values that changed since the last update into the page.
        /// JavaScript calls are dropped before the map exists, so wait for its 'ready' message.
        func apply(to webView: WKWebView) {
            guard isLoaded, let new = latest else { return }

            if new.style != (applied?.style ?? loadedStyle) {
                webView.evaluateJavaScript("changeStyle('\(new.style.styleURL)');")
            }
            if new.region != appliedRegion {
                appliedRegion = new.region
                webView.evaluateJavaScript("setBounds(\(new.region.jsBounds));")
            }
            let wasShowingLocation = applied?.showsUserLocation ?? false
            if new.showsUserLocation && (!wasShowingLocation || new.userLocation != applied?.userLocation) {
                webView.evaluateJavaScript("showUserLocation(\(new.userLocation.latitude), \(new.userLocation.longitude));")
            } else if !new.showsUserLocation && wasShowingLocation {
                webView.evaluateJavaScript("hideUserLocation();")
            }
            if new.placemark !== applied?.placemark {
                if let coordinate = new.placemark?.location?.coordinate {
                    webView.evaluateJavaScript("addMarker(\(coordinate.latitude), \(coordinate.longitude));")
                } else {
                    webView.evaluateJavaScript("clearMarker();")
                }
            }
            applied = new
        }

        // MARK: - WKScriptMessageHandler

        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            guard let body = message.body as? [String: Any] else { return }
            switch body["type"] as? String {
            case "ready":
                isLoaded = true
                if let webView = message.webView { apply(to: webView) }
            case "region":
                guard let region = MKCoordinateRegion(bounds: body) else { return }
                // Record it as applied first so the binding update doesn't push the region back into the page.
                appliedRegion = region
                latest?.region = region
            default:
                break
            }
        }

    }

}
