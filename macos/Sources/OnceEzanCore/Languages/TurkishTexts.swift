/// Türkçe.
struct TurkishTexts: Texts {
    func prayerName(_ prayer: Prayer) -> String {
        switch prayer {
        case .fajr: "Sabah"
        case .dhuhr: "Öğle"
        case .asr: "İkindi"
        case .maghrib: "Akşam"
        case .isha: "Yatsı"
        }
    }

    var today: String { "Bugün" }
    var location: String { "Konum" }
    var sound: String { "Ses" }
    var general: String { "Genel" }
    var about: String { "Hakkında" }
    var settings: String { "Ayarlar" }
    var openWindow: String { "Pencerede aç" }
    var quit: String { "Çıkış" }
    var back: String { "Geri" }

    var nextAdhan: String { "Sıradaki ezan" }
    var adhanNow: String { "Ezan vakti" }
    var soundIsOff: String { "Ses kapalı" }
    func inTime(_ duration: String) -> String { "\(duration) sonra" }
    var momentarily: String { "birazdan" }
    var todayWord: String { "bugün" }
    var tomorrowWord: String { "yarın" }
    func timeline(down: String, quiet: String, back: String) -> String {
        "\(down) ses azalır · \(quiet) ezan · \(back) ses geri gelir"
    }
    var tryNow: String { "Şimdi dene" }
    var skipNext: String { "Sonrakini atla" }
    var skipThis: String { "Bu ezanı geç" }
    var undoSkip: String { "Atlamayı geri al" }
    var willBeSkipped: String { "atlanacak" }
    var refreshTimes: String { "Vakitleri güncelle" }
    func timesSource(method: String, online: Bool) -> String {
        "\(method) · \(online ? "internetten" : "bu Mac'te hesaplandı")"
    }
    var timesInPlaceZone: String { "Saatler seçili konumun saatiyle." }
    var active: String { "Açık" }

    var statusStarting: String { "Başlatılıyor" }
    var statusNeedsPlace: String { "Konumunu seç" }
    var statusOff: String { "Kapalı" }
    func statusFadingDown(_ prayer: String) -> String { "\(prayer): ses azalıyor" }
    func statusQuiet(_ prayer: String) -> String { "\(prayer): ezan vakti, ses kapalı" }
    var statusRestoring: String { "Ses geri geliyor" }
    func statusCall(_ app: String) -> String { "Görüşme var (\(app)). Ses kısılmadı." }
    func statusNext(_ prayer: String, _ day: String, _ time: String) -> String { "Sonraki: \(prayer), \(day) \(time)" }
    var statusNoneLeft: String { "Seçili ezan yok" }

    var previewFull: String { "Deneme: ses azalacak, şarkı duracak, sonra geri gelecek." }
    var previewVolumeOnly: String { "Deneme: ses azalacak, sonra geri gelecek." }
    var previewBusy: String { "Şu an ezan vakti. Bitince deneyebilirsin." }
    var skippedThis: String { "Bu ezan geçildi, ses açılıyor." }
    func willSkip(_ prayer: String) -> String { "\(prayer) ezanı atlanacak." }
    var skipUndone: String { "Atlama geri alındı." }
    var nothingToSkip: String { "Atlanacak ezan yok." }
    var choosePlaceFirst: String { "Önce konumu seç." }
    var refreshing: String { "Vakitler güncelleniyor…" }
    var refreshed: String { "Vakitler güncellendi." }
    var offline: String { "Bağlantı kurulamadı. Vakitler bu Mac'te hesaplandı." }
    var waitingForLocation: String { "Konum bekleniyor…" }
    var locationDenied: String { "Konum izni verilmedi. Şehir arayabilirsin." }
    var locationUnavailable: String { "Konum alınamadı. Şehir arayabilirsin." }
    func placeSet(_ label: String) -> String { "Konum: \(label)" }
    var grantHint: String { "Sistem Ayarları → Gizlilik ve Güvenlik → Erişilebilirlik'te Önce Ezan'ı aç." }
    var granted: String { "İzin verildi. Ezanda şarkı durdurulacak." }
    var settingsNotSaved: String { "Ayarlar kaydedilemedi." }
    func loginItemFailed(_ reason: String) -> String { "Açılışta başlatma ayarlanamadı: \(reason)" }
    var searchFailed: String { "Arama yapılamadı. İnternet bağlantını kontrol et." }

    var noticeNoPlace: String { "Vakitler için konumunu seç." }
    var choosePlace: String { "Konum seç" }
    var noticePermission: String { "Şarkıyı durdurmak için macOS izni gerekiyor." }
    var noticePermissionDetail: String { "İzin yoksa yalnızca ses kapanır." }
    var allow: String { "İzin ver…" }
    func outputCannotFade(_ device: String) -> String {
        "\(device): ses yavaşça kısılamıyor, ezanda doğrudan kapatılır."
    }
    func outputFixed(_ device: String) -> String { "\(device): bu çıkışın sesi buradan değiştirilemiyor." }
    var noOutput: String { "Ses çıkışı bulunamadı." }

    var selectedPlace: String { "Seçili konum" }
    var notChosenYet: String { "Henüz seçilmedi" }
    var country: String { "Ülke" }
    var timeZone: String { "Saat dilimi" }
    var searchCity: String { "Şehir ara" }
    var searchPrompt: String { "Şehir ya da ilçe adı" }
    var searching: String { "Aranıyor…" }
    var noResults: String { "Sonuç yok" }
    var useMyLocation: String { "Konumumu kullan" }
    var locationPrivacy: String { "Konumun yalnızca bulunduğun yeri seçmek için kullanılır." }
    var turkeyDistricts: String { "Türkiye: il ve ilçe" }
    var province: String { "İl" }
    var district: String { "İlçe" }
    var choose: String { "Seç" }
    var calculation: String { "Hesaplama" }
    var method: String { "Yöntem" }
    func recommended(_ name: String) -> String { "Önerilen (\(name))" }
    var asrSchool: String { "İkindi hesabı" }
    var schoolStandard: String { "Standart (Şafii, Maliki, Hanbeli)" }
    var schoolHanafi: String { "Hanefi" }
    var methodFootnote: String {
        "Önerilen yöntem, ülkenin resmî takvimine en yakın olandır. Camindeki vakitten farklıysa buradan değiştir."
    }

    var durations: String { "Süreler" }
    var fadeDownTitle: String { "Ezandan önce ses azalır" }
    var quietTitle: String { "Sessiz kalır" }
    var fadeUpTitle: String { "Ses geri gelir" }
    var secondsUnit: String { "sn" }
    var minutesUnit: String { "dk" }
    var decrease: String { "Azalt" }
    var increase: String { "Artır" }
    var music: String { "Müzik" }
    var pauseMusic: String { "Ezanda şarkıyı durdur" }
    var pauseMusicDetail: String { "Bitince kaldığı yerden devam eder." }
    var calls: String { "Görüşmeler" }
    var respectCalls: String { "Görüşme sırasında dokunma" }
    var respectCallsDetail: String { "Bir uygulama mikrofonu kullanıyorsa ses kısılmaz." }
    var tryNowDetail: String { "15 saniyede ne olacağını gösterir." }
    func summary(down: Int, quiet: Int, up: Int) -> String {
        "Ezandan \(down) saniye önce ses azalır. Ezan anında ses kapanır ve şarkı durur. "
            + "\(quiet) dakika sonra \(up) saniyede geri gelir."
    }

    var language: String { "Dil" }
    var systemLanguage: String { "Sistem dili" }
    var launchAtLogin: String { "Mac açılınca başlat" }
    var showMenuBarIcon: String { "Menü çubuğunda göster" }
    var showMenuBarIconDetail: String { "Kapalıyken uygulamayı Uygulamalar klasöründen açarsın." }
    var activeTitle: String { "Ezanlarda sesi kıs" }
    var activeDetail: String { "Kapalıyken uygulama hiçbir şeye dokunmaz." }

    var version: String { "Sürüm" }
    var aboutText: String {
        "Ezan okunurken Mac'in sesini kısar ve şarkıyı durdurur; bitince kaldığı yerden devam ettirir."
    }
    var basedOn: String { "Windows ve Android için yazılan Önce Ezan'ın Mac sürümü." }
    var timesFrom: String { "Vakitler: Aladhan (aladhan.com)" }
    var openLogFolder: String { "Günlük klasörünü aç" }
    var originalProject: String { "Özgün proje" }
}
