//
//  RootView.swift
//  MacMaps
//
//  Created by Brad Leege on 11/30/21.
//

import MapKit
import SwiftUI

struct RootView: View {
           
    var body: some View {
        NavigationStack { // Mac Catalyst only shows .toolbar and .searchable inside one
            MapContentView()
        }
    }
}

#Preview {
    RootView()
}
