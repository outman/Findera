//
//  SettingsView.swift
//  Findera
//

import SwiftUI

struct SettingsView: View {
    @Bindable var settings: AppSettings

    var body: some View {
        TabView {
            GeneralSettingsView(settings: settings)
                .tabItem { Label(L10n.text("settings.tab.general", "General"), systemImage: "gearshape") }
            ToolbarSettingsView()
                .tabItem { Label(L10n.text("settings.tab.toolbar", "Toolbar"), systemImage: "macwindow") }
            ContextMenuSettingsView(settings: settings)
                .tabItem { Label(L10n.text("settings.tab.contextMenu", "Context Menu"), systemImage: "contextualmenu.and.cursorarrow") }
            TerminalSettingsView(settings: settings)
                .tabItem { Label(L10n.text("settings.tab.terminals", "Terminals"), systemImage: "terminal") }
            PermissionSettingsView()
                .tabItem { Label(L10n.text("settings.tab.permissions", "Permissions"), systemImage: "lock.shield") }
        }
        .frame(width: 480)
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
