//
//  ActionError.swift
//  Findera
//

import Foundation

/// Why a function couldn't run.
nonisolated enum ActionError: LocalizedError, Equatable {
    case targetNotFound
    case automationDenied
    case copyPath
    case finderQuery(String)
    case terminalNotFound(TerminalID)
    case createFile(String)
    case openTerminal(String)

    var errorDescription: String? {
        switch self {
        case .targetNotFound:
            L10n.text("error.targetNotFound", "No target folder was found.")
        case .automationDenied:
            L10n.text("error.automationDenied", "Findera needs permission to control Finder. Allow it under Privacy & Security → Automation.")
        case .copyPath:
            L10n.text("error.copyPath", "Can't copy the path.")
        case .finderQuery(let message):
            L10n.format("error.finderQuery", "Can't read the Finder selection: %@", message)
        case .terminalNotFound(let terminal):
            L10n.format("error.terminalNotFound", "The terminal app wasn't found: %@", terminal.displayName)
        case .createFile(let message):
            L10n.format("error.createFile", "Can't create the file: %@", message)
        case .openTerminal(let message):
            L10n.format("error.openTerminal", "Can't open the terminal: %@", message)
        }
    }
}
