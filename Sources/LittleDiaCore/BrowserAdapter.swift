import CoreGraphics
import Foundation

/// Everything browser-specific lives here, so supporting another Chromium browser means adding one adapter.
public struct BrowserAdapter: Equatable, Sendable {
    public let name: String
    public let bundleID: String
    /// Native-messaging manifest folders, relative to ~/Library/Application Support.
    public let nativeHostDirectories: [String]
    /// Height the browser adds above a popup's page area (title bar and address row).
    public let chromeHeight: CGFloat
    /// The browser's user-data folder (profiles), relative to ~/Library/Application Support.
    public let userDataDirectory: String?
    /// Code-signing requirement the browser's running process must meet before its helper may connect.
    public let codeRequirement: String?
    /// The colour of a popup's title bar, which the title-bar buttons' backdrop must match.
    public let titleBarColor: AppearanceColor?

    public init(name: String, bundleID: String, nativeHostDirectories: [String], chromeHeight: CGFloat = 0,
                userDataDirectory: String? = nil, codeRequirement: String? = nil, titleBarColor: AppearanceColor? = nil) {
        self.name = name
        self.bundleID = bundleID
        self.nativeHostDirectories = nativeHostDirectories
        self.chromeHeight = chromeHeight
        self.userDataDirectory = userDataDirectory
        self.codeRequirement = codeRequirement
        self.titleBarColor = titleBarColor
    }

    /// Dia's folder is reported as the first two, but Dia 1.61.0 was seen reading Chrome's (2026-12-15), even on a Mac
    /// without Chrome. Installing to all three settles which one it reads.
    public static let dia = BrowserAdapter(name: "Dia", bundleID: "company.thebrowser.dia",
                                           nativeHostDirectories: ["Dia/NativeMessagingHosts", "Dia/User Data/NativeMessagingHosts",
                                                                  "Google/Chrome/NativeMessagingHosts"],
                                           chromeHeight: 72,   // measured 2026-10-23
                                           userDataDirectory: "Dia/User Data",
                                           // Dia's own designated requirement, narrowed to The Browser Company's team.
                                           codeRequirement: #"anchor apple generic and identifier "company.thebrowser.dia" and certificate leaf[subject.OU] = "S6N382Y83G""#,
                                           // Measured 2026-10-24 from screenshots of a little window.
                                           titleBarColor: AppearanceColor(light: RGBColor(red: 255, green: 255, blue: 255),
                                                                          dark: RGBColor(red: 32, green: 36, blue: 42)))
    public static let chrome = BrowserAdapter(name: "Chrome", bundleID: "com.google.Chrome",
                                              nativeHostDirectories: ["Google/Chrome/NativeMessagingHosts"])
    public static let all: [BrowserAdapter] = [.dia, .chrome]

    public static func forBundleID(_ bundleID: String) -> BrowserAdapter? {
        all.first { $0.bundleID == bundleID }
    }
}

/// An sRGB colour, 0–255 per channel.
public struct RGBColor: Equatable, Sendable {
    public let red: UInt8
    public let green: UInt8
    public let blue: UInt8

    public init(red: UInt8, green: UInt8, blue: UInt8) {
        self.red = red
        self.green = green
        self.blue = blue
    }
}

/// A colour that differs between light and dark mode.
public struct AppearanceColor: Equatable, Sendable {
    public let light: RGBColor
    public let dark: RGBColor

    public init(light: RGBColor, dark: RGBColor) {
        self.light = light
        self.dark = dark
    }
}

/// Whether macOS pins an app to one desktop (Dock › Options › Assign To). If it does, every new window of that app
/// opens on that desktop, which defeats little windows.
public enum DesktopAssignment {
    /// `appBindings` is the `app-bindings` dictionary from the `com.apple.spaces` preferences; keys are lowercased bundle IDs.
    public static func isAssigned(bundleID: String, appBindings: [String: Any]) -> Bool {
        appBindings[bundleID.lowercased()] != nil
    }
}
