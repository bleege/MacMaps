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
        .commands {
            HelpCommands()
        }

        // Opened with a value so choosing Help again reuses the open window.
        WindowGroup("MacMaps Help", id: "help", for: Int.self) { _ in
            HelpView()
        }
    }
}

private struct HelpCommands: Commands {

    @Environment(\.openWindow) private var openWindow

    var body: some Commands {
        CommandGroup(replacing: .help) {
            Button("MacMaps Help") {
                openWindow(id: "help", value: 0)
            }
            .keyboardShortcut("?")
        }
    }

}
