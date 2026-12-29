import Testing
import UIKit
@testable import SwiftUIInterfaceOrientation

@Suite("InterfaceOrientationManager", .serialized)
@MainActor
struct InterfaceOrientationManagerTests {
    typealias Mask = UIInterfaceOrientationMask

    private let manager = InterfaceOrientationManager.shared

    init() { manager.removeAllConstraints() }

    @Test(
        "Two views share their common orientations or fall back to defaults until one disappears",
        .tags(.registration, .intersection),
        arguments: [
            (Mask.allButUpsideDown, Mask.portrait, Mask.portrait),
            (.portrait, .allButUpsideDown, .portrait),
            (.landscape, .landscapeLeft, .landscapeLeft),
            (.allButUpsideDown, .landscape, .landscape),
            (.portrait, .portrait, .portrait),
            (.portrait, .landscape, .all),
            (.landscapeLeft, .landscapeRight, .all)
        ]
    )
    func activeViews(first: Mask, second: Mask, expected: Mask) {
        let firstID = UUID()
        let secondID = UUID()

        manager.register(orientations: first, id: firstID)
        #expect(manager.supportedInterfaceOrientations == first)

        manager.register(orientations: second, id: secondID)
        #expect(manager.supportedInterfaceOrientations == expected)

        manager.unregister(orientationsWithID: firstID)
        #expect(manager.supportedInterfaceOrientations == second)

        manager.unregister(orientationsWithID: secondID)
        #expect(manager.supportedInterfaceOrientations == .all)
    }

    @Test("Changing a view's mask replaces its previous constraint", .tags(.registration))
    func updateConstraint() {
        let id = UUID()
        defer { manager.unregister(orientationsWithID: id) }

        manager.register(orientations: .portrait, id: id)
        #expect(manager.supportedInterfaceOrientations == .portrait)

        manager.register(orientations: .landscape, id: id)
        #expect(manager.supportedInterfaceOrientations == .landscape)

        manager.register(orientations: .allButUpsideDown, id: id)
        #expect(manager.supportedInterfaceOrientations == .allButUpsideDown)

        manager.register(orientations: .all, id: id)
        #expect(manager.supportedInterfaceOrientations == .all)
    }

    @Test("Removing an unknown view leaves the active constraint intact", .tags(.registration))
    func unregisterUnknownView() {
        let id = UUID()
        defer { manager.unregister(orientationsWithID: id) }

        manager.register(orientations: .portrait, id: id)
        manager.unregister(orientationsWithID: UUID())

        #expect(manager.supportedInterfaceOrientations == .portrait)
    }

    @Test("Dismissing nested views restores each previous intersection", .tags(.intersection, .registration))
    func nestedViews() {
        let outer = UUID()
        let middle = UUID()
        let inner = UUID()
        defer { manager.unregister(orientationsWithID: outer) }

        // Each pair shares two orientations, but only portrait is common to all three.
        manager.register(orientations: .allButUpsideDown, id: outer)
        manager.register(orientations: [.portrait, .landscapeLeft, .portraitUpsideDown], id: middle)
        manager.register(orientations: [.portrait, .landscapeRight, .portraitUpsideDown], id: inner)
        #expect(manager.supportedInterfaceOrientations == .portrait)

        manager.unregister(orientationsWithID: inner)
        #expect(manager.supportedInterfaceOrientations == [.portrait, .landscapeLeft])

        manager.unregister(orientationsWithID: middle)
        #expect(manager.supportedInterfaceOrientations == .allButUpsideDown)
    }
}
