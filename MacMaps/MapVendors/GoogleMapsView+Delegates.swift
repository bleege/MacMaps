//
//  GoogleMapsView+Delegates.swift
//  MacMaps
//
//  Created by Brad Leege on 2/19/22.
//

import Foundation
import WebKit

extension GoogleMapsView {

    final class Coordinator: NSObject, WKNavigationDelegate {

        var latest: GoogleMapsView?
        private var applied: GoogleMapsView?
        private let loadedStyle: MapContentViewModel.GoogleMapStyles
        private var isLoaded = false

        init(loadedStyle: MapContentViewModel.GoogleMapStyles) {
            self.loadedStyle = loadedStyle
        }

        /// Pushes only the values that changed since the last update into the page.
        /// JavaScript calls are dropped before the page loads, so wait for `didFinish`.
        func apply(to webView: WKWebView) {
            guard isLoaded, let new = latest else { return }

            if applied == nil {
                webView.evaluateJavaScript("setZoom(8);")
            }
            if new.style != (applied?.style ?? loadedStyle) {
                webView.evaluateJavaScript("changeStyle('\(new.style.styleURL)');")
            }
            if new.center != applied?.center {
                webView.evaluateJavaScript("setCenter(\(new.center.latitude), \(new.center.longitude));")
            }
            if new.showsUserLocation != (applied?.showsUserLocation ?? false) {
                webView.evaluateJavaScript(new.showsUserLocation
                    ? "showUserLocation(\(new.center.latitude), \(new.center.longitude));"
                    : "hideUserLocation();")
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

        // MARK: - WKNavigationDelegate

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            isLoaded = true
            apply(to: webView)
        }

    }

}
