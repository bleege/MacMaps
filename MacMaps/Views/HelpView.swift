//
//  HelpView.swift
//  MacMaps
//
//  Created by Brad Leege on 1/2/27.
//

import SwiftUI

/// Trackpad gestures for each vendor's map. They come from the vendors' SDKs, so recheck them after an SDK upgrade.
struct HelpView: View {

    var body: some View {
        List {
            Section {
                Text("""
                    Each map has its own trackpad gestures. Swipe directions assume Natural Scrolling is on in \
                    System Settings > Trackpad. If it's off, swipe the opposite way.
                    """)
            }
            Section(MapVendor.appleMaps.rawValue) {
                LabeledContent("Move", value: "Swipe with two fingers, or click and drag.")
                LabeledContent("Zoom in", value: "Spread two fingers apart, or double-click.")
                LabeledContent("Zoom out", value: "Pinch two fingers together, or Option-double-click.")
                LabeledContent("Zoom smoothly", value: "Hold Shift and drag, or hold Shift and swipe with two fingers.")
                LabeledContent("Rotate", value: "Turn two fingers, or hold Option and drag left or right.")
                LabeledContent("Change camera angle",
                               value: "Hold Option and drag up or down. If the map stays flat, zoom in first.")
            }
            Section(MapVendor.googleMaps.rawValue) {
                LabeledContent("Move", value: "Click and drag.")
                LabeledContent("Zoom in", value: "Swipe down with two fingers, or double-click.")
                LabeledContent("Zoom out", value: "Swipe up with two fingers.")
                LabeledContent("Rotate", value: "Not available.")
                LabeledContent("Change camera angle", value: "Not available.")
                Text("Spreading two fingers apart enlarges the picture, not the map. To undo it, pinch them together.")
            }
            Section(MapVendor.mapbox.rawValue) {
                LabeledContent("Move", value: "Swipe with two fingers, or click and drag.")
                LabeledContent("Zoom in", value: "Spread two fingers apart, or double-click.")
                LabeledContent("Zoom out", value: "Pinch two fingers together.")
                LabeledContent("Rotate", value: "Turn two fingers. Click the compass to face north again.")
                LabeledContent("Change camera angle", value: "Not available with a trackpad.")
            }
        }
    }

}

#Preview {
    HelpView()
}
