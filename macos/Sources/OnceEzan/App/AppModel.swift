import AppKit
import Observation
import OnceEzanCore

/// The app's state: the settings, today's times, and what is happening now.
@Observable
final class AppModel {
    /// Every change is saved at once and the scheduler looks again.
    var settings: Settings {
        didSet {
            if settings != oldValue {
                settingsDidChange(from: oldValue)
            }
        }
    }

    let places: Places
    let debug: DebugOptions
    let search = PlaceSearch()

    /// The page the main window shows.
    var windowPane = Pane.today

    /// What the scheduler is doing.
    private(set) var status = StatusLine.starting
    /// The answer to the last button, shown for a few seconds.
    private(set) var notice = ""
    private(set) var todayTimes: DayTimes = [:]
    /// True when today's times came from the service, false when this Mac worked them out.
    private(set) var timesAreDownloaded = false
    /// The next ezan the app will act on.
    private(set) var upcoming: QuietWindow?
    /// The ezan being acted on right now.
    private(set) var current: QuietWindow?
    /// An ezan the user asked to skip and that has not passed yet.
    private(set) var skipped: QuietWindow?
    private(set) var isLocating = false
    private(set) var isRefreshing = false
    /// macOS lets the app press the play/pause key.
    private(set) var canPressKeys = MediaKey.isAllowed
    private(set) var output = OutputState.ready

    /// Opens the main window on a page. Set by the app delegate.
    @ObservationIgnored var showWindow: (Pane) -> Void = { _ in }
    /// Tells the menu-bar scene that "show in menu bar" changed. Set by the app delegate.
    @ObservationIgnored var menuBarSymbolChanged: (Bool) -> Void = { _ in }

    @ObservationIgnored private var cache: TimesCache
    @ObservationIgnored private var scheduler: Scheduler?
    @ObservationIgnored private lazy var audio = makeAudioEngine()
    @ObservationIgnored private let locationFinder = LocationFinder()
    @ObservationIgnored private var lastFetch: ContinuousClock.Instant?
    @ObservationIgnored private var testWindow: QuietWindow?
    @ObservationIgnored private var hasAskedForKeys = false
    @ObservationIgnored private var permissionWatch: Task<Void, Never>?
    @ObservationIgnored private var noticeTimer: Task<Void, Never>?
    @ObservationIgnored private(set) var hasShutDown = false

    init() {
        let debug = DebugOptions(arguments: CommandLine.arguments)
        self.debug = debug
        canPressKeys = debug.keyPermission ?? MediaKey.isAllowed
        settings = Settings.load(from: AppPaths.settings)
        cache = TimesCache.load(from: AppPaths.cache)
        if let url = AppPaths.places, let loaded = try? Places.load(from: url) {
            places = loaded
        } else {
            places = Places(districts: [])
            AppLog.write("the list of Turkish districts could not be read")
        }
        if let pane = debug.pane {
            windowPane = pane
        }
    }

    // MARK: - Language and place

    var language: Language {
        debug.language ?? Language.resolve(settings.language, preferred: Locale.preferredLanguages)
    }

    var texts: any Texts { language.texts }

    /// The clock of the chosen place; the Mac's own clock until one is chosen.
    var placeTime: PlaceTime {
        settings.place?.time ?? PlaceTime(zone: .current)
    }

    var statusText: String {
        texts.line(for: status, time: placeTime)
    }

    /// The asr school in use, for the picker.
    var school: AsrSchool {
        get { settings.school }
        set { settings.asrSchool = newValue }
    }

    // MARK: - Life cycle

    func start() {
        AppLog.write("Önce Ezan starting")
        if let startsIn = debug.testWindowStartsIn {
            testWindow = makeTestWindow(startsIn: startsIn, quietSeconds: debug.testWindowQuietSeconds)
        }
        let scheduler = Scheduler(
            audio: audio,
            recoversWhenIdle: settings.holding,
            plan: { [weak self] now in
                self?.plan(at: now)
                    ?? Plan(enabled: false, located: false, windows: [], time: PlaceTime(zone: .current))
            },
            respectsCalls: { [weak self] in self?.settings.respectCalls ?? false },
            onStatus: { [weak self] status in self?.statusChanged(status) }
        )
        self.scheduler = scheduler
        scheduler.start()
        refresh()
        if settings.located {
            startRefresh(force: false)
        }
        if let message = debug.message {
            notice = message
        }
        if let text = debug.searchText {
            search.query = text
            if debug.choosesFirstResult {
                Task {
                    try? await Task.sleep(for: .seconds(3))
                    if let first = search.suggestions.first {
                        choose(first)
                    }
                }
            }
        }
        if let delay = debug.hidesSymbolAfter {
            Task {
                try? await Task.sleep(for: .seconds(delay))
                AppLog.write("before switching it off, \(MenuBarSymbol.shared.report)")
                settings.showsMenuBarIcon = false
                try? await Task.sleep(for: .seconds(2))
                AppLog.write("after switching it off, \(MenuBarSymbol.shared.report)")
                try? await Task.sleep(for: .seconds(4))
                AppLog.write("six seconds after, \(MenuBarSymbol.shared.report)")
            }
        }
        if debug.previewAtLaunch {
            Task {
                try? await Task.sleep(for: .seconds(2))
                preview()
            }
        }
    }

    /// Gives the sound back before the app goes away.
    func shutdown() async {
        guard !hasShutDown else { return }
        AppLog.write("shutting down")
        scheduler?.stop()
        permissionWatch?.cancel()
        noticeTimer?.cancel()
        await audio.shutdown()
        hasShutDown = true
    }

    /// Shuts down first and only then asks macOS to end the app, so quitting never waits on itself.
    func quit() {
        Task {
            await shutdown()
            NSApp.terminate(nil)
        }
    }

    // MARK: - Actions

    /// "Try it now": shows in about fifteen seconds how the sound will change.
    func preview() {
        if scheduler?.isBusy == true {
            say(texts.previewBusy)
            return
        }
        canPressKeys = keysAllowed
        say(settings.pauseMedia && canPressKeys ? texts.previewFull : texts.previewVolumeOnly)
        Task { await audio.preview() }
    }

    /// Skips the ezan in progress, or the next one.
    func skip() {
        let now = Date.now
        if let key = scheduler?.currentKey, scheduler?.isBusy == true {
            settings.skip = key
            say(texts.skippedThis)
        } else if let next = Schedule.next(in: makePlan(at: now).windows, after: now) {
            settings.skip = next.key
            say(texts.willSkip(texts.prayerName(next.prayer)))
        } else {
            say(texts.nothingToSkip)
        }
    }

    func undoSkip() {
        settings.skip = nil
        say(texts.skipUndone)
    }

    func refreshTimes() {
        guard settings.located else {
            say(texts.choosePlaceFirst)
            return
        }
        if startRefresh(force: true) {
            say(texts.refreshing)
        }
    }

    /// Asks macOS to let the app press the play/pause key.
    func requestKeyPermission() {
        let pane = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
        if hasAskedForKeys, let pane {
            NSWorkspace.shared.open(pane)
        } else {
            MediaKey.requestAccess()
            hasAskedForKeys = true
        }
        say(texts.grantHint)
        watchForKeyPermission()
    }

    func openLogFolder() {
        NSWorkspace.shared.open(AppPaths.directory)
    }

    func openOriginalProject() {
        if let url = URL(string: "https://github.com/davutcanakbas/onceezan") {
            NSWorkspace.shared.open(url)
        }
    }

    // MARK: - Choosing the place

    /// The user picked a line under the city search field.
    func choose(_ suggestion: PlaceSuggestion) {
        Task {
            guard let place = await search.resolve(suggestion) else {
                say(texts.searchFailed)
                return
            }
            search.clear()
            select(place)
        }
    }

    /// Turkey's two pickers: a new province starts at its first district.
    func ilChanged() {
        guard !settings.il.isEmpty else { return }
        var updated = settings
        let names = places.ilceler(of: updated.il)
        if !names.contains(updated.ilce) {
            updated.ilce = names.first ?? ""
        }
        apply(district: updated)
    }

    func ilceChanged() {
        guard !settings.il.isEmpty, !settings.ilce.isEmpty else { return }
        apply(district: settings)
    }

    func locate() {
        guard !isLocating else { return }
        isLocating = true
        say(texts.waitingForLocation)
        Task {
            let answer = await locationFinder.locate()
            await locationArrived(answer)
            isLocating = false
        }
    }

    private func locationArrived(_ answer: LocationAnswer) async {
        switch answer {
        case .denied:
            say(texts.locationDenied)
        case .unavailable:
            say(texts.locationUnavailable)
        case .found(let latitude, let longitude):
            let town = await PlaceResolver.town(latitude: latitude, longitude: longitude, locale: language.locale)
            let isInTurkey = town.map { $0.countryCode == "TR" } ?? (TimeZone.current.identifier == Place.turkeyZone)
            // In Turkey the district's centre is kept, as in the original; elsewhere the town, to about a kilometre.
            if isInTurkey, let district = places.nearest(latitude: latitude, longitude: longitude) {
                select(district.place, il: district.il, ilce: district.ilce)
            } else {
                select(town ?? PlaceResolver.fallback(latitude: latitude, longitude: longitude))
            }
        }
    }

    /// Makes a place the one the app follows.
    private func select(_ place: Place, il: String = "", ilce: String = "") {
        var updated = settings
        updated.place = place
        updated.il = il
        updated.ilce = ilce
        settings = updated
        say(texts.placeSet(place.label))
    }

    private func apply(district candidate: Settings) {
        var updated = candidate
        guard let district = places.find(il: updated.il, ilce: updated.ilce) else {
            settings = updated
            return
        }
        updated.il = district.il
        updated.ilce = district.ilce
        let isNewPlace = updated.place != district.place
        updated.place = district.place
        settings = updated
        if isNewPlace {
            say(texts.placeSet(district.place.label))
        }
    }

    // MARK: - Plan

    /// What the scheduler acts on at this moment.
    func plan(at now: Date) -> Plan {
        downloadIfNeeded()
        return makePlan(at: now)
    }

    private func makePlan(at now: Date, honoursSkip: Bool = true) -> Plan {
        guard let place = settings.place else {
            return Plan(enabled: settings.enabled, located: false, windows: [], time: PlaceTime(zone: .current))
        }
        let time = place.time
        let today = time.day(of: now)
        var days: [CivilDay: [Prayer: ClockTime]] = [:]
        for offset in -1...1 {
            let day = today.adding(days: offset)
            let clocks = times(on: day, place: place)
            var parsed: [Prayer: ClockTime] = [:]
            for prayer in Prayer.allCases {
                parsed[prayer] = clocks[prayer.rawValue].flatMap { ClockTime($0) }
            }
            days[day] = parsed
        }
        var windows = Schedule.windows(
            days: days,
            enabled: settings.prayers.enabled,
            fadeDownSeconds: settings.fadeDownSeconds,
            quietMinutes: settings.quietMinutes,
            fadeUpSeconds: settings.fadeUpSeconds,
            skip: honoursSkip ? activeSkip(today: today) : nil,
            time: time
        )
        if let testWindow, !honoursSkip || testWindow.key != settings.skip {
            windows.append(testWindow)
            windows.sort { $0.fadeStart < $1.fadeStart }
        }
        return Plan(enabled: settings.enabled, located: true, windows: windows, time: time)
    }

    /// Downloaded times when we have them, otherwise the same method worked out here.
    private func times(on day: CivilDay, place: Place) -> DayTimes {
        cache.day(day, latitude: place.latitude, longitude: place.longitude, variant: variant(for: place))
            ?? PrayerCalculator.times(
                latitude: place.latitude, longitude: place.longitude, day: day,
                timeZoneHours: place.time.offsetHours(on: day),
                method: settings.method, school: settings.school
            )
    }

    private func variant(for place: Place) -> String {
        TimesCache.variant(method: settings.method, school: settings.school, zoneID: place.timeZoneID)
    }

    /// The ezan the user asked to skip. One from an earlier day no longer counts.
    private func activeSkip(today: CivilDay) -> String? {
        guard let skip = settings.skip else { return nil }
        guard let day = skip.split(separator: ":").first.flatMap({ CivilDay(iso: String($0)) }) else {
            return skip
        }
        return day < today.adding(days: -1) ? nil : skip
    }

    /// The skipped ezan, while there is still time to take the skip back.
    private func pendingSkip(at now: Date) -> QuietWindow? {
        guard let key = settings.skip else { return nil }
        return makePlan(at: now, honoursSkip: false).windows.first { $0.key == key && $0.fadeEnd > now }
    }

    private func makeTestWindow(startsIn: Double, quietSeconds: Double) -> QuietWindow {
        let fadeStart = Date.now.addingTimeInterval(startsIn)
        let quietStart = fadeStart.addingTimeInterval(Double(settings.fadeDownSeconds))
        let quietEnd = quietStart.addingTimeInterval(quietSeconds)
        return QuietWindow(
            prayer: .dhuhr,
            day: placeTime.day(of: fadeStart),
            fadeStart: fadeStart,
            quietStart: quietStart,
            quietEnd: quietEnd,
            fadeEnd: quietEnd.addingTimeInterval(Double(settings.fadeUpSeconds)),
            key: "test"
        )
    }

    // MARK: - Downloading the times

    /// What a download is asked for. A change of any part means other times.
    private struct TimesRequest: Equatable {
        let place: Place
        let method: PrayerMethod
        let school: AsrSchool

        var variant: String {
            TimesCache.variant(method: method, school: school, zoneID: place.timeZoneID)
        }
    }

    private func timesRequest(for settings: Settings) -> TimesRequest? {
        settings.place.map { TimesRequest(place: $0, method: settings.method, school: settings.school) }
    }

    private func downloadIfNeeded() {
        guard let place = settings.place else { return }
        let today = place.time.day(of: .now)
        let variant = variant(for: place)
        let hasToday = cache.day(today, latitude: place.latitude, longitude: place.longitude, variant: variant) != nil
        let hasTomorrow =
            cache.day(today.adding(days: 1), latitude: place.latitude, longitude: place.longitude, variant: variant) != nil
        if hasToday && hasTomorrow { return }
        // Offline: try again every half hour, and use the calculation meanwhile.
        if let lastFetch, ContinuousClock.now - lastFetch < .seconds(1800) { return }
        startRefresh(force: false)
    }

    @discardableResult
    private func startRefresh(force: Bool) -> Bool {
        guard let request = timesRequest(for: settings), !isRefreshing else { return false }
        isRefreshing = true
        Task {
            let changed = await download(request, force: force)
            isRefreshing = false
            lastFetch = .now
            if timesRequest(for: settings) != request {
                // The place or the method changed while we waited: ask again for the new one.
                lastFetch = nil
                startRefresh(force: false)
                return
            }
            scheduler?.wake()
            refresh()
            if force {
                say(changed ? texts.refreshed : texts.offline)
            }
        }
        return true
    }

    private func download(_ request: TimesRequest, force: Bool) async -> Bool {
        let place = request.place
        let today = place.time.day(of: .now)
        let near = [today.adding(days: -1), today, today.adding(days: 1)]
        var changed = false
        var monthFailed = false
        var force = force
        var seen: Set<String> = []
        for probe in near {
            guard seen.insert(probe.monthKey).inserted else { continue }
            let isCached = cache.hasMonth(
                probe.monthKey, latitude: place.latitude, longitude: place.longitude, variant: request.variant
            )
            if !force, isCached { continue }
            let month = await AladhanClient.fetchMonth(
                year: probe.year, month: probe.month, place: place, method: request.method, school: request.school
            )
            guard timesRequest(for: settings) == request else { return changed }
            guard let month else {
                monthFailed = true
                continue
            }
            cache.store(
                month, monthKey: probe.monthKey,
                latitude: place.latitude, longitude: place.longitude, variant: request.variant
            )
            changed = true
            force = false
        }
        if monthFailed {
            // The service's month list is sometimes out of order while single days still answer.
            for day in near {
                let isCached = cache.day(
                    day, latitude: place.latitude, longitude: place.longitude, variant: request.variant
                ) != nil
                if isCached { continue }
                let answer = await AladhanClient.fetchDay(day, place: place, method: request.method, school: request.school)
                guard timesRequest(for: settings) == request else { return changed }
                guard let answer else { continue }
                cache.storeDays(
                    answer, latitude: place.latitude, longitude: place.longitude, variant: request.variant
                )
                changed = true
            }
        }
        if changed {
            AppLog.write("times read from the service for \(place.name) (\(request.variant))")
            do {
                try cache.save(to: AppPaths.cache)
            } catch {
                AppLog.write("the times could not be saved: \(error.localizedDescription)")
            }
        }
        return changed
    }

    // MARK: - Keeping the view current

    /// Reads again what the pages show. Called when a page comes on screen too.
    func refresh() {
        canPressKeys = keysAllowed
        output = OutputState.current
        let now = Date.now
        guard let place = settings.place else {
            todayTimes = [:]
            timesAreDownloaded = false
            upcoming = nil
            current = nil
            skipped = nil
            return
        }
        let today = place.time.day(of: now)
        timesAreDownloaded =
            cache.day(today, latitude: place.latitude, longitude: place.longitude, variant: variant(for: place)) != nil
        todayTimes = times(on: today, place: place)
        let windows = makePlan(at: now).windows
        upcoming = Schedule.next(in: windows, after: now)
        current = scheduler?.currentKey.flatMap { key in windows.first { $0.key == key } }
        skipped = pendingSkip(at: now)
    }

    private func statusChanged(_ status: StatusLine) {
        self.status = status
        refresh()
    }

    /// What the pages show. The sound engine asks macOS itself before it presses a key.
    private var keysAllowed: Bool {
        debug.keyPermission ?? MediaKey.isAllowed
    }

    /// Shows a short answer for a few seconds.
    private func say(_ text: String) {
        notice = text
        noticeTimer?.cancel()
        noticeTimer = Task {
            try? await Task.sleep(for: .seconds(8))
            if !Task.isCancelled {
                notice = ""
            }
        }
    }

    // MARK: - Reacting to changes

    private func settingsDidChange(from old: Settings) {
        do {
            try settings.save(to: AppPaths.settings)
        } catch {
            AppLog.write("the settings could not be saved: \(error.localizedDescription)")
            say(texts.settingsNotSaved)
        }
        if settings.pauseMedia != old.pauseMedia {
            let pausesMedia = settings.pauseMedia
            Task { await audio.setPausesMedia(pausesMedia) }
        }
        if settings.located, settings.launchAtLogin != old.launchAtLogin || !old.located {
            if let problem = LoginItem.apply(settings.launchAtLogin) {
                say(texts.loginItemFailed(problem))
            }
        }
        if timesRequest(for: settings) != timesRequest(for: old) {
            lastFetch = nil
            startRefresh(force: false)
        }
        if settings.showsMenuBarIcon != old.showsMenuBarIcon {
            if !settings.showsMenuBarIcon {
                // The symbol is about to go: leave the window open so the app can still be found.
                showWindow(.general)
            }
            menuBarSymbolChanged(settings.showsMenuBarIcon)
        }
        scheduler?.wake()
        refresh()
    }

    private func makeAudioEngine() -> AudioEngine {
        AudioEngine(
            rememberedVolume: settings.rememberedVolume,
            pausesMedia: settings.pauseMedia,
            events: AudioEngineEvents(
                rememberVolume: { [weak self] volume in
                    Task { @MainActor in self?.settings.rememberedVolume = volume }
                },
                holdingChanged: { [weak self] isHolding in
                    Task { @MainActor in self?.settings.holding = isHolding }
                }
            )
        )
    }

    /// After the permission dialog, notice the moment the user allows the key.
    private func watchForKeyPermission() {
        permissionWatch?.cancel()
        permissionWatch = Task {
            for _ in 0..<90 {
                try? await Task.sleep(for: .seconds(2))
                if Task.isCancelled { return }
                if MediaKey.isAllowed {
                    canPressKeys = true
                    say(texts.granted)
                    return
                }
            }
        }
    }
}
