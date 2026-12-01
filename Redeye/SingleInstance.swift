import AppKit

/// Keeps a second copy of Redeye from adding another menu bar icon.
enum SingleInstance {
    /// Bundle IDs that count as the same app: Release (`com.kevin.redeye`) and Debug
    /// (`com.kevin.redeye.debug`) builds are separate apps, but they mustn't run side by side.
    static func siblingBundleIDs(of bundleID: String) -> [String] {
        let base = bundleID.hasSuffix(".debug") ? String(bundleID.dropLast(".debug".count)) : bundleID
        return [base, "\(base).debug"]
    }

    /// Other running copies of Redeye, Release or Debug, not counting this process.
    static func otherInstances(
        of bundleID: String? = Bundle.main.bundleIdentifier,
        excluding pid: pid_t = getpid()
    ) -> [NSRunningApplication] {
        guard let bundleID else { return [] }
        return siblingBundleIDs(of: bundleID)
            .flatMap { NSRunningApplication.runningApplications(withBundleIdentifier: $0) }
            .filter { $0.processIdentifier != pid && !$0.isTerminated }
    }

    /// True if this copy should quit because another one is already running.
    /// Unit tests are hosted in the app, so they're allowed to run alongside it.
    static func shouldQuit(environment: [String: String] = ProcessInfo.processInfo.environment) -> Bool {
        guard environment["XCTestConfigurationFilePath"] == nil else { return false }
        return !otherInstances().isEmpty
    }
}
