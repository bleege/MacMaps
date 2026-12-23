//
//  MacMapsApp.swift
//  MacMaps
//
//  Created by Brad Leege on 11/30/21.
//

import Logging
import SwiftUI

@main
struct MacMapsApp: App {
    init() {
        // The single place logging is configured; must run before any Logger is created.
        LoggingSystem.bootstrap { label in
            var handler = StreamLogHandler.standardOutput(label: label)
            #if DEBUG
            handler.logLevel = .debug
            #else
            handler.logLevel = .notice
            #endif
            return handler
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
