import SwiftUIInterfaceOrientation
import Testing
import UIKit

@Suite("Configuration", .tags(.configuration))
struct ConfigurationTests {
    @Test("Custom defaults preserve a single landscape side and upside-down portrait")
    func customOrientations() {
        let config = InterfaceOrientationManager.Configuration(
            defaultOrientations: [.landscapeRight, .portraitUpsideDown]
        )
        #expect(config.defaultOrientations == [.landscapeRight, .portraitUpsideDown])
    }

    @Test("Missing Info.plist orientations allow all orientations", .tags(.infoPlist))
    func fromInfoPlist() {
        // The package test host has no UISupportedInterfaceOrientations entry.
        let config = InterfaceOrientationManager.Configuration.fromInfoPlist()
        #expect(config.defaultOrientations == .all)
    }
}
