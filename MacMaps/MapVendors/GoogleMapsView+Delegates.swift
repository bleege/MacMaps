//
//  GoogleMapsView+Delegates.swift
//  MacMaps
//
//  Created by Brad Leege on 2/19/22.
//

import Foundation
import MapKit
import WebKit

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
