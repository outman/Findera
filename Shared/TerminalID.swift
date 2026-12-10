//
//  TerminalID.swift
//  Findera
//

import Foundation

/// The terminals Findera can open, in display order.
nonisolated enum TerminalID: String, CaseIterable, Codable, Hashable, Sendable {
    case terminal
    case iterm2
    case ghostty
    case warp
    case hyper
    case cmux
    case kaku
    case wezterm
    case alacritty
    case kitty
    case tabby

    nonisolated enum OpenMethod: Equatable, Sendable {
        /// Hands the folder to the app.
        case openFolder
        /// Launches a new instance with these arguments, followed by the folder.
        case arguments([String])
    }

    var displayName: String {
        switch self {
        case .terminal: "Terminal"
        case .iterm2: "iTerm2"
        case .ghostty: "Ghostty"
        case .warp: "Warp"
        case .hyper: "Hyper"
        case .cmux: "cmux"
        case .kaku: "Kaku"
        case .wezterm: "WezTerm"
        case .alacritty: "Alacritty"
        case .kitty: "kitty"
        case .tabby: "Tabby"
        }
    }

    var bundleIdentifier: String {
        switch self {
        case .terminal: "com.apple.Terminal"
        case .iterm2: "com.googlecode.iterm2"
        case .ghostty: "com.mitchellh.ghostty"
        case .warp: "dev.warp"
        case .hyper: "co.zeit.hyper"
        case .cmux: "com.cmuxterm.app"
        case .kaku: "fun.tw93.kaku"
        case .wezterm: "com.github.wez.wezterm"
        case .alacritty: "io.alacritty"
        case .kitty: "net.kovidgoyal.kitty"
        case .tabby: "org.tabby"
        }
    }

    /// Taken from OpenInTerminal's launch commands.
    var openMethod: OpenMethod {
        switch self {
        case .wezterm: .arguments(["start", "--cwd"])
        case .alacritty: .arguments(["--working-directory"])
        case .kitty: .arguments(["--single-instance", "--instance-group", "1", "--directory"])
        case .tabby: .arguments(["--directory"])
        default: .openFolder
        }
    }
}
