/// Français.
struct FrenchTexts: Texts {
    func prayerName(_ prayer: Prayer) -> String {
        switch prayer {
        case .fajr: "Fajr"
        case .dhuhr: "Dhuhr"
        case .asr: "Asr"
        case .maghrib: "Maghrib"
        case .isha: "Icha"
        }
    }

    var today: String { "Aujourd’hui" }
    var location: String { "Lieu" }
    var sound: String { "Son" }
    var general: String { "Général" }
    var about: String { "À propos" }
    var settings: String { "Réglages" }
    var openWindow: String { "Ouvrir dans une fenêtre" }
    var quit: String { "Quitter" }
    var back: String { "Retour" }

    var nextAdhan: String { "Prochain adhan" }
    var adhanNow: String { "Heure de l’adhan" }
    var soundIsOff: String { "Le son est coupé" }
    func inTime(_ duration: String) -> String { "dans \(duration)" }
    var momentarily: String { "dans un instant" }
    var todayWord: String { "aujourd’hui" }
    var tomorrowWord: String { "demain" }
    func timeline(down: String, quiet: String, back: String) -> String {
        "\(down) le son baisse · \(quiet) adhan · \(back) le son revient"
    }
    var tryNow: String { "Essayer" }
    var skipNext: String { "Ignorer le prochain" }
    var skipThis: String { "Ignorer celui-ci" }
    var undoSkip: String { "Ne plus ignorer" }
    var willBeSkipped: String { "sera ignoré" }
    var refreshTimes: String { "Mettre à jour les horaires" }
    func timesSource(method: String, online: Bool) -> String {
        "\(method) · \(online ? "depuis Internet" : "calculés sur ce Mac")"
    }
    var timesInPlaceZone: String { "Horaires à l’heure locale du lieu choisi." }
    var active: String { "Activé" }

    var statusStarting: String { "Démarrage" }
    var statusNeedsPlace: String { "Choisissez votre lieu" }
    var statusOff: String { "Désactivé" }
    func statusFadingDown(_ prayer: String) -> String { "\(prayer) : le son baisse" }
    func statusQuiet(_ prayer: String) -> String { "\(prayer) : adhan, son coupé" }
    var statusRestoring: String { "Le son revient" }
    func statusCall(_ app: String) -> String { "Appel en cours (\(app)). Son inchangé." }
    func statusNext(_ prayer: String, _ day: String, _ time: String) -> String { "Prochain : \(prayer), \(day) \(time)" }
    var statusNoneLeft: String { "Aucun adhan sélectionné" }

    var previewFull: String { "Essai : le son baisse, la musique se met en pause, puis tout revient." }
    var previewVolumeOnly: String { "Essai : le son baisse, puis revient." }
    var previewBusy: String { "C’est l’heure de l’adhan. Vous pourrez essayer ensuite." }
    var skippedThis: String { "Cet adhan est ignoré, le son revient." }
    func willSkip(_ prayer: String) -> String { "L’adhan de \(prayer) sera ignoré." }
    var skipUndone: String { "L’adhan ne sera plus ignoré." }
    var nothingToSkip: String { "Aucun adhan à ignorer." }
    var choosePlaceFirst: String { "Choisissez d’abord un lieu." }
    var refreshing: String { "Mise à jour des horaires…" }
    var refreshed: String { "Horaires mis à jour." }
    var offline: String { "Connexion impossible. Les horaires ont été calculés sur ce Mac." }
    var waitingForLocation: String { "En attente de la position…" }
    var locationDenied: String { "Accès à la position refusé. Vous pouvez chercher une ville." }
    var locationUnavailable: String { "Position indisponible. Vous pouvez chercher une ville." }
    func placeSet(_ label: String) -> String { "Lieu : \(label)" }
    var grantHint: String {
        "Dans Réglages Système → Confidentialité et sécurité → Accessibilité, activez Önce Ezan."
    }
    var granted: String { "Autorisé. La musique se mettra en pause à l’adhan." }
    var settingsNotSaved: String { "Impossible d’enregistrer les réglages." }
    func loginItemFailed(_ reason: String) -> String { "Impossible de régler l’ouverture à la connexion : \(reason)" }
    var searchFailed: String { "Recherche impossible. Vérifiez votre connexion Internet." }

    var noticeNoPlace: String { "Choisissez votre lieu pour voir les horaires." }
    var choosePlace: String { "Choisir le lieu" }
    var noticePermission: String { "La mise en pause de la musique nécessite une autorisation macOS." }
    var noticePermissionDetail: String { "Sans elle, seul le son est coupé." }
    var allow: String { "Autoriser…" }
    func outputCannotFade(_ device: String) -> String {
        "\(device) : le volume ne peut pas baisser progressivement ici, le son est coupé à l’adhan."
    }
    func outputFixed(_ device: String) -> String {
        "\(device) : le volume de cette sortie ne peut pas être modifié d’ici."
    }
    var noOutput: String { "Aucune sortie audio trouvée." }

    var selectedPlace: String { "Lieu choisi" }
    var notChosenYet: String { "Pas encore choisi" }
    var country: String { "Pays" }
    var timeZone: String { "Fuseau horaire" }
    var searchCity: String { "Chercher une ville" }
    var searchPrompt: String { "Nom de la ville" }
    var searching: String { "Recherche…" }
    var noResults: String { "Aucun résultat" }
    var useMyLocation: String { "Utiliser ma position" }
    var locationPrivacy: String { "Votre position sert uniquement à choisir le lieu où vous êtes." }
    var turkeyDistricts: String { "Turquie : province et district" }
    var province: String { "Province" }
    var district: String { "District" }
    var choose: String { "Choisir" }
    var calculation: String { "Calcul" }
    var method: String { "Méthode" }
    func recommended(_ name: String) -> String { "Recommandée (\(name))" }
    var asrSchool: String { "Calcul de l’Asr" }
    var schoolStandard: String { "Standard (chaféite, malikite, hanbalite)" }
    var schoolHanafi: String { "Hanafite" }
    var methodFootnote: String {
        "La méthode recommandée est la plus proche du calendrier officiel du pays. "
            + "Si elle diffère des horaires de votre mosquée, changez-la ici."
    }

    var durations: String { "Durées" }
    var fadeDownTitle: String { "Le son baisse avant l’adhan" }
    var quietTitle: String { "Reste silencieux" }
    var fadeUpTitle: String { "Le son revient" }
    var secondsUnit: String { "s" }
    var minutesUnit: String { "min" }
    var decrease: String { "Diminuer" }
    var increase: String { "Augmenter" }
    var music: String { "Musique" }
    var pauseMusic: String { "Mettre la musique en pause à l’adhan" }
    var pauseMusicDetail: String { "Elle reprend là où elle s’était arrêtée." }
    var calls: String { "Appels" }
    var respectCalls: String { "Ne rien changer pendant un appel" }
    var respectCallsDetail: String { "Quand une app utilise le micro, le son n’est pas baissé." }
    var tryNowDetail: String { "Montre en 15 secondes ce qui va se passer." }
    func summary(down: Int, quiet: Int, up: Int) -> String {
        "Le son baisse \(down) secondes avant l’adhan. À l’adhan, il se coupe et la musique se met en pause. "
            + "Après \(quiet) \(quiet == 1 ? "minute" : "minutes"), il revient en \(up) secondes."
    }

    var language: String { "Langue" }
    var systemLanguage: String { "Langue du système" }
    var launchAtLogin: String { "Ouvrir à la connexion" }
    var showMenuBarIcon: String { "Afficher dans la barre des menus" }
    var showMenuBarIconDetail: String { "Si désactivé, ouvrez l’app depuis le dossier Applications." }
    var activeTitle: String { "Baisser le son aux adhans" }
    var activeDetail: String { "Si désactivé, l’app ne change rien." }

    var version: String { "Version" }
    var aboutText: String {
        "Baisse le son du Mac et met la musique en pause pendant l’adhan, puis rétablit les deux."
    }
    var basedOn: String { "La version Mac d’Önce Ezan, d’abord écrit pour Windows et Android." }
    var timesFrom: String { "Horaires : Aladhan (aladhan.com)" }
    var openLogFolder: String { "Ouvrir le dossier du journal" }
    var originalProject: String { "Projet d’origine" }
}
