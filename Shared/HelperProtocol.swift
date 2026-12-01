import Foundation

/// The Redeye app's bundle ID: `com.kevin.redeye`, or `com.kevin.redeye.debug` for Debug builds
/// (`REDEYE_BUNDLE_ID` in the project). Debug builds are a separate app with their own helper, so
/// launchd and LaunchServices never mix the two up. The helper's own bundle ID is this plus `.helper`.
nonisolated let appBundleIdentifier: String = {
    let id = Bundle.main.bundleIdentifier ?? "com.kevin.redeye"
    return id.hasSuffix(".helper") ? String(id.dropLast(".helper".count)) : id
}()

/// Mach service and launchd label of the privileged helper that runs `pmset disablesleep`.
nonisolated let helperMachServiceName = "\(appBundleIdentifier).helper"

/// What Redeye can ask the helper over XPC. Compiled into both the app and the helper.
@objc(RedeyeHelperProtocol)
nonisolated protocol HelperProtocol {
    /// Turns `pmset -a disablesleep` on or off for this connection. Replies true on success.
    /// Sleep is turned back on when the last connection asking for it lets go or disconnects.
    func setSleepDisabled(_ disabled: Bool, reply: @escaping @Sendable (Bool) -> Void)
}
