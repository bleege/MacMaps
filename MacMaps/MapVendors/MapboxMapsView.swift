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

struct MapboxMapsView: NSViewRepresentable {

    var center: CLLocationCoordinate2D
    var style: MapContentViewModel.MapboxStyles
    var placemark: CLPlacemark?
    var showsUserLocation: Bool

    func makeCoordinator() -> Coordinator { Coordinator(loadedStyle: style) }

    func makeNSView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator

        if let filePath = Bundle.main.path(forResource: "mapbox", ofType: "html"),
           let mapboxAccessToken = Bundle.main.object(forInfoDictionaryKey: "MAPBOX_ACCESS_TOKEN") as? String {
            do {
                let contentToLoad = try String(contentsOfFile: filePath)
                    .replacingOccurrences(of: "MAPBOX_ACCESS_TOKEN", with: mapboxAccessToken)
                    .replacingOccurrences(of: "MAPBOX_STYLE_URL", with: style.styleURL)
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
