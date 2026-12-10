//
//  AppAction.swift
//  Findera
//

import Foundation

/// The three functions Findera offers.
nonisolated enum AppAction: String, CaseIterable, Codable, Sendable {
    case newFile
    case copyPath
    case openTerminal

    /// The order the functions appear in.
    static let displayOrder: [AppAction] = [.newFile, .copyPath, .openTerminal]

    var title: String {
        switch self {
        case .newFile: L10n.text("action.newFile", "New File…")
        case .copyPath: L10n.text("action.copyPath", "Copy Path")
        case .openTerminal: L10n.text("action.openTerminal", "Open Terminal")
        }
    }
}
