//
//  SettingsView.swift
//  Findera
//

import AppKit
import SwiftUI

struct SettingsView: View {
    @Bindable var settings: AppSettings

    private let generalTitle = L10n.text("settings.tab.general", "General")
    private let toolbarTitle = L10n.text("settings.tab.toolbar", "Toolbar")
    private let contextMenuTitle = L10n.text("settings.tab.contextMenu", "Context Menu")
    private let terminalsTitle = L10n.text("settings.tab.terminals", "Terminals")
    private let permissionsTitle = L10n.text("settings.tab.permissions", "Permissions")

    // The title bar uses equal-width segments. Size all five for the longest translation.
    private var windowWidth: CGFloat {
        let titles = [generalTitle, toolbarTitle, contextMenuTitle, terminalsTitle, permissionsTitle]
        let font = NSFont.systemFont(ofSize: NSFont.systemFontSize, weight: .medium)
        let widest = titles.map { ($0 as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
        let tabWidth = ceil(widest) + 20
        let windowControlsAndMargins: CGFloat = 120
        return max(480, tabWidth * CGFloat(titles.count) + windowControlsAndMargins)
    }

    var body: some View {
        TabView {
            GeneralSettingsView(settings: settings)
                .tabItem { Label(generalTitle, systemImage: "gearshape") }
            ToolbarSettingsView()
                .tabItem { Label(toolbarTitle, systemImage: "macwindow") }
            ContextMenuSettingsView(settings: settings)
                .tabItem { Label(contextMenuTitle, systemImage: "contextualmenu.and.cursorarrow") }
            TerminalSettingsView(settings: settings)
                .tabItem { Label(terminalsTitle, systemImage: "terminal") }
            PermissionSettingsView()
                .tabItem { Label(permissionsTitle, systemImage: "lock.shield") }
        }
        .frame(width: windowWidth)
    }
}

struct GeneralSettingsView: View {
    @Bindable var settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section {
                Toggle(isOn: $settings.launchAtLogin) {
                    Text(L10n.text("settings.launchAtLogin", "Launch at login"))
                }
                if settings.launchAtLoginNeedsApproval {
                    Text(L10n.text("settings.launchAtLogin.needsApproval", "Findera is turned off in System Settings. Allow it under Login Items & Extensions."))
                        .font(.callout)
                        .foregroundStyle(.secondary)
                } else {
                    Text(L10n.text("settings.launchAtLogin.hint", "Move Findera to the Applications folder before turning this on."))
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
            }
            Section {
                Toggle(isOn: $settings.showStatusItem) {
                    Text(L10n.text("settings.statusItem", "Show icon in menu bar"))
                }
            }
        }
        .formStyle(.grouped)
        .alert(
            L10n.text("alert.failed", "The action failed"),
            isPresented: Binding(get: { settings.launchAtLoginFailure != nil }, set: { if !$0 { settings.launchAtLoginFailure = nil } })
        ) {
            Button(L10n.text("alert.ok", "OK"), role: .cancel) {}
        } message: {
            Text(settings.launchAtLoginFailure ?? "")
        }
    }
}

struct PermissionSettingsView: View {
    @State private var denied = false

    var body: some View {
        Form {
            Section {
                LabeledContent(L10n.text("settings.permissions.finder", "Control Finder")) {
                    Text(denied
                        ? L10n.text("settings.permissions.denied", "Denied")
                        : L10n.text("settings.permissions.notDenied", "Allowed, or not asked yet"))
                }
            }
            Section {
                Text(L10n.text("settings.permissions.hint", "Only the menu bar menu needs this permission."))
                    .font(.callout)
                    .foregroundStyle(.secondary)
                Button(L10n.text("settings.openSystemSettings", "Open System Settings")) {
                    AutomationPermission.showSettings()
                }
            }
        }
        .formStyle(.grouped)
        .onAppear { denied = AutomationPermission.isDenied }
    }
}
