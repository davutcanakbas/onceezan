import AppKit

/// Starts the app, opens the main window, and gives the sound back before quitting.
final class AppDelegate: NSObject, NSApplicationDelegate {
    let model = AppModel()

    override init() {
        super.init()
        // "Show in menu bar" is kept equal to the setting both ways: macOS switches it off
        // too, when the user drags the symbol out of the menu bar.
        let symbol = MenuBarSymbol.shared
        symbol.isShown = model.settings.showsMenuBarIcon
        model.menuBarSymbolChanged = { isShown in
            symbol.isShown = isShown
        }
        symbol.onChange = { [model] isShown in
            if model.settings.showsMenuBarIcon != isShown {
                model.settings.showsMenuBarIcon = isShown
            }
        }
    }
    private lazy var mainWindow = MainWindowController(model: model)
    private lazy var panelPreview = PanelPreview(model: model)
    private var isShuttingDown = false
    private var terminationSignal: DispatchSourceSignal?

    func applicationDidFinishLaunching(_ notification: Notification) {
        if model.debug.soundReport {
            printSoundReport()
            exit(0)
        }
        // A test run with its own data folder may run beside the real app.
        if AppPaths.testHome == nil, let other = otherRunningCopy() {
            other.activate()
            exit(0)
        }
        let wasOpenedAtLogin = Self.wasOpenedAtLogin || model.debug.staysInMenuBar
        model.showWindow = { [weak self] pane in self?.mainWindow.show(pane) }
        model.start()
        quitCleanlyOnTerminationSignal()
        if let path = model.debug.panelSnapshotPath {
            panelPreview.show()
            takePicture(of: { [weak self] in self?.panelPreview.contentView }, to: path)
        } else if !model.settings.located {
            mainWindow.show(.location)
        } else if model.debug.showWindow || !wasOpenedAtLogin {
            // Opened by hand: show the window. Opened by the Mac at login: stay in the menu bar.
            mainWindow.show(model.windowPane)
        }
        if let path = model.debug.snapshotPath {
            takePicture(of: { [weak self] in self?.mainWindow.contentView }, to: path)
        }
    }

    /// Opening the app again while it runs shows the window.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        mainWindow.show(model.windowPane)
        return false
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    /// Logout, restart or "Quit" from outside: give the sound back first.
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        if model.hasShutDown {
            return .terminateNow
        }
        if !isShuttingDown {
            isShuttingDown = true
            Task {
                await model.shutdown()
                sender.reply(toApplicationShouldTerminate: true)
            }
            // macOS waits inside its own loop here, and the task above may not get a turn.
            // A timer always fires; the sound is then restored at the next launch instead.
            let fallback = Timer(timeInterval: 3, repeats: false) { _ in
                MainActor.assumeIsolated {
                    sender.reply(toApplicationShouldTerminate: true)
                }
            }
            RunLoop.main.add(fallback, forMode: .common)
        }
        return .terminateLater
    }

    /// macOS says in its launch message when it opened the app as a login item.
    private static var wasOpenedAtLogin: Bool {
        guard let event = NSAppleEventManager.shared().currentAppleEvent,
              event.eventID == AEEventID(kAEOpenApplication)
        else { return false }
        return event.paramDescriptor(forKeyword: AEKeyword(keyAEPropData))?.enumCodeValue
            == OSType(keyAELaunchedAsLogInItem)
    }

    /// For the `--snapshot` arguments: waits for the page to settle, saves the picture, quits.
    private func takePicture(of view: @escaping () -> NSView?, to path: String) {
        Task {
            try? await Task.sleep(for: .seconds(model.debug.snapshotDelay))
            ViewSnapshot.save(view(), to: path)
            AppLog.write(MenuBarSymbol.shared.report)
            model.quit()
        }
    }

    /// `kill`, or a shutdown that does not ask first: still give the sound back before going.
    private func quitCleanlyOnTerminationSignal() {
        signal(SIGTERM, SIG_IGN)
        let source = DispatchSource.makeSignalSource(signal: SIGTERM, queue: .main)
        source.setEventHandler { [weak self] in
            MainActor.assumeIsolated {
                self?.model.quit()
            }
        }
        source.resume()
        terminationSignal = source
    }

    private func otherRunningCopy() -> NSRunningApplication? {
        guard let id = Bundle.main.bundleIdentifier else { return nil }
        return NSRunningApplication.runningApplications(withBundleIdentifier: id).first { $0 != .current }
    }

    private func printSoundReport() {
        if let device = VolumeDevice.defaultOutput {
            let volume = device.volume.map { String(Int(($0 * 100).rounded())) } ?? "-"
            print("output: \(device.name) | volume \(volume) | can set volume: \(device.canSetVolume) | can mute: \(device.canMute)")
        } else {
            print("output: none")
        }
        print("may press the play/pause key: \(MediaKey.isAllowed)")
        print("call in progress: \(SoundActivity.callApp() ?? "no")")
        for line in SoundActivity.report() {
            print("  \(line)")
        }
    }
}
