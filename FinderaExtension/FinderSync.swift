//
//  FinderSync.swift
//  FinderaExtension
//

import Cocoa
import FinderSync
import OSLog

/// Supplies the Finder toolbar button and the context menu items.
/// It never runs a function itself; it hands each one to the app.
final class FinderSync: FIFinderSync {
    private let log = Logger(subsystem: "cn.basecrypto.Findera", category: "extension")
    private let controller = FIFinderSyncController.default()
    private let dispatcher: RequestDispatching

    /// Finder creates this class from Objective-C with init(). An initializer that only Swift can
    /// call leaves that call to trap, so init() has to stay overridden here.
    override init() {
        dispatcher = WorkspaceRequestDispatcher()
        super.init()

        // targetedURL() and selectedItemURLs() only answer inside monitored folders,
        // so monitor every volume.
        controller.directoryURLs = Self.mountedVolumes()
        _ = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didMountNotification, object: nil, queue: .main
        ) { [weak self] notification in
            guard let url = notification.userInfo?[NSWorkspace.volumeURLUserInfoKey] as? URL else { return }
            // The block is delivered on the main queue.
            MainActor.assumeIsolated {
                _ = self?.controller.directoryURLs.insert(url)
            }
        }
    }

    private static func mountedVolumes() -> Set<URL> {
        Set(FileManager.default.mountedVolumeURLs(includingResourceValuesForKeys: nil, options: [.skipHiddenVolumes]) ?? [])
    }

    // MARK: - Toolbar button

    override var toolbarItemName: String { "Findera" }

    override var toolbarItemToolTip: String {
        L10n.text("toolbar.tooltip", "New file, copy path, or open a terminal")
    }

    override var toolbarItemImage: NSImage {
        let image = NSImage(named: "ToolbarGlyph") ?? NSImage()
        image.isTemplate = true
        return image
    }

    // MARK: - Menus

    override func menu(for menuKind: FIMenuKind) -> NSMenu {
        let placement: MenuPlacement
        switch menuKind {
        case .toolbarItemMenu:
            placement = .toolbar
        case .contextualMenuForItems, .contextualMenuForContainer:
            placement = .contextMenu
        case .contextualMenuForSidebar:
            return NSMenu()
        @unknown default:
            return NSMenu()
        }

        let context = currentContext()
        return MenuEntryConverter.menu(
            from: MenuModel.entries(
                for: placement,
                settings: SharedSettings.read(from: AppGroup.defaults),
                availability: .init(
                    directory: TargetResolver.directory(for: context) != nil,
                    paths: !TargetResolver.paths(for: context).isEmpty
                )
            ),
            target: self,
            action: #selector(performMenuCommand(_:))
        )
    }

    @objc private func performMenuCommand(_ sender: NSMenuItem) {
        guard let command = MenuCommand(menuItem: sender) else { return }
        switch command {
        case .settings:
            dispatcher.dispatch(ActionRequestCodec.settingsURL)
        case .action(let action, let terminal):
            let request = ActionRequest(action: action, context: currentContext(), terminal: terminal)
            guard let url = ActionRequestCodec.url(for: request) else {
                log.error("The request is too large to send.")
                return
            }
            dispatcher.dispatch(url)
        }
    }

    private func currentContext() -> FinderContext {
        FinderContext(targeted: controller.targetedURL(), items: controller.selectedItemURLs() ?? [])
    }
}
