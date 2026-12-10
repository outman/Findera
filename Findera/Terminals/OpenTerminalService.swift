//
//  OpenTerminalService.swift
//  Findera
//

import AppKit

/// Opens a folder in a terminal app.
nonisolated enum OpenTerminalService {
    /// Always opens a new window.
    @MainActor
    static func open(_ directory: URL, in terminal: TerminalID, registry: TerminalRegistry) async throws {
        guard let appURL = registry.appURL(for: terminal) else {
            throw ActionError.terminalNotFound(terminal)
        }
        let configuration = NSWorkspace.OpenConfiguration()
        switch terminal.openMethod {
        case .openFolder:
            _ = try await NSWorkspace.shared.open([directory], withApplicationAt: appURL, configuration: configuration)
        case .arguments(let arguments):
            // The same as `open -na <app> --args <arguments> <folder>`.
            configuration.arguments = arguments + [directory.path]
            configuration.createsNewApplicationInstance = true
            _ = try await NSWorkspace.shared.openApplication(at: appURL, configuration: configuration)
        }
    }
}
