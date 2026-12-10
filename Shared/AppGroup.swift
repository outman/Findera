//
//  AppGroup.swift
//  Findera
//

import Foundation
import Security

/// The app group the app and the extension share.
nonisolated enum AppGroup {
    /// Read from the signed entitlements, so the team ID isn't copied into the source.
    static var identifier: String {
        if let task = SecTaskCreateFromSelf(nil),
           let groups = SecTaskCopyValueForEntitlement(task, "com.apple.security.application-groups" as CFString, nil) as? [String],
           let first = groups.first {
            return first
        }
        return "cn.basecrypto.Findera.shared"
    }

    static var defaults: UserDefaults? {
        UserDefaults(suiteName: identifier)
    }
}
