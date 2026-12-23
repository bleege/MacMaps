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
import Logging

private let logger = Logger(label: "MapboxMapsView")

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
                let contentToLoad = try String(contentsOfFile: filePath, encoding: .utf8)
                    .replacingOccurrences(of: "MAPBOX_ACCESS_TOKEN", with: mapboxAccessToken)
                    .replacingOccurrences(of: "MAPBOX_STYLE_URL", with: style.styleURL)
                    .replacingOccurrences(of: "INITIAL_BOUNDS", with: region.jsBounds)
                webView.loadHTMLString(contentToLoad, baseURL: nil)
            } catch {
                logger.error("Error loading Mapbox HTML: \(error)")
            }
        }

        return webView
    }

    func updateNSView(_ webView: WKWebView, context: Context) {
        context.coordinator.latest = self
        context.coordinator.apply(to: webView)
    }

}

extension MapboxMapsView {

    final class Coordinator: NSObject, WKScriptMessageHandler {

        var latest: MapboxMapsView?
        private var applied: MapboxMapsView?
        // Kept separately: `region` is a Binding, so applied.region would read the live value, not what was applied.
        private var appliedRegion: MKCoordinateRegion
        private let loadedStyle: MapContentViewModel.MapboxStyles
        private var isLoaded = false

        init(loadedStyle: MapContentViewModel.MapboxStyles, loadedRegion: MKCoordinateRegion) {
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
