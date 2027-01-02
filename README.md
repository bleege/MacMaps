# MacMaps

Explore the world using different Map Vendors, Styles, and Data all within a native macOS application.

### Vendors

* Apple Maps
* Google Maps
* Mapbox

### Features

* Map Styles per Map Vendor
* Geocoding via Map Vendor
* Multiple Windows for comparison
* Trackpad gesture guide per Map Vendor in the Help menu

### Tech Stack

* SwiftUI
* MVVM
* GeoJSON SDK
  * https://github.com/kiliankoe/GeoJSON
  * MIT License

### Known Issues

* Google Maps uses the Google Map JavaScript API and is rendered within a `WKWebView`.  This is due to their iOS SDK not being compatible with macOS or Mac Catalyst.
* Mapbox uses the native Mapbox Maps SDK for iOS, which has no plain macOS build, so MacMaps is a Mac Catalyst app.
  * Mapbox's Catalyst frameworks ship without the symlinks code signing needs; `fix-mapbox-frameworks.sh` repairs the embedded copies during the build.
