/// العربية. Read from right to left.
struct ArabicTexts: Texts {
    func prayerName(_ prayer: Prayer) -> String {
        switch prayer {
        case .fajr: "الفجر"
        case .dhuhr: "الظهر"
        case .asr: "العصر"
        case .maghrib: "المغرب"
        case .isha: "العشاء"
        }
    }

    var today: String { "اليوم" }
    var location: String { "الموقع" }
    var sound: String { "الصوت" }
    var general: String { "عام" }
    var about: String { "حول" }
    var settings: String { "الإعدادات" }
    var openWindow: String { "فتح في نافذة" }
    var quit: String { "إنهاء" }
    var back: String { "رجوع" }

    var nextAdhan: String { "الأذان القادم" }
    var adhanNow: String { "وقت الأذان" }
    var soundIsOff: String { "الصوت مغلق" }
    func inTime(_ duration: String) -> String { "بعد \(duration)" }
    var momentarily: String { "بعد قليل" }
    var todayWord: String { "اليوم" }
    var tomorrowWord: String { "غدًا" }
    func timeline(down: String, quiet: String, back: String) -> String {
        "\(down) ينخفض الصوت · \(quiet) الأذان · \(back) يعود الصوت"
    }
    var tryNow: String { "جرّب الآن" }
    var skipNext: String { "تخطَّ القادم" }
    var skipThis: String { "تخطَّ هذا الأذان" }
    var undoSkip: String { "تراجع عن التخطي" }
    var willBeSkipped: String { "سيُتخطّى" }
    var refreshTimes: String { "تحديث الأوقات" }
    func timesSource(method: String, online: Bool) -> String {
        // Starts with a right-to-left mark: the method's name is Latin, the sentence is not.
        "\u{200F}\(method) · \(online ? "من الإنترنت" : "محسوبة على هذا الـ Mac")"
    }
    var timesInPlaceZone: String { "الأوقات بتوقيت الموقع المختار." }
    var active: String { "مفعَّل" }

    var statusStarting: String { "جارٍ التشغيل" }
    var statusNeedsPlace: String { "اختر موقعك" }
    var statusOff: String { "متوقف" }
    func statusFadingDown(_ prayer: String) -> String { "\(prayer): الصوت ينخفض" }
    func statusQuiet(_ prayer: String) -> String { "\(prayer): وقت الأذان، الصوت مغلق" }
    var statusRestoring: String { "الصوت يعود" }
    func statusCall(_ app: String) -> String { "مكالمة جارية (\(app)). لم يُخفض الصوت." }
    func statusNext(_ prayer: String, _ day: String, _ time: String) -> String { "القادم: \(prayer)، \(day) \(time)" }
    var statusNoneLeft: String { "لا يوجد أذان محدد" }

    var previewFull: String { "تجربة: سينخفض الصوت وتتوقف الموسيقى ثم يعودان." }
    var previewVolumeOnly: String { "تجربة: سينخفض الصوت ثم يعود." }
    var previewBusy: String { "الآن وقت الأذان. يمكنك التجربة بعد انتهائه." }
    var skippedThis: String { "تم تخطي هذا الأذان، الصوت يعود." }
    func willSkip(_ prayer: String) -> String { "سيُتخطّى أذان \(prayer)." }
    var skipUndone: String { "تم التراجع عن التخطي." }
    var nothingToSkip: String { "لا يوجد أذان لتخطيه." }
    var choosePlaceFirst: String { "اختر الموقع أولًا." }
    var refreshing: String { "جارٍ تحديث الأوقات…" }
    var refreshed: String { "تم تحديث الأوقات." }
    var offline: String { "تعذّر الاتصال. حُسبت الأوقات على هذا الـ Mac." }
    var waitingForLocation: String { "بانتظار الموقع…" }
    var locationDenied: String { "لم يُسمح بالوصول إلى الموقع. يمكنك البحث عن مدينة." }
    var locationUnavailable: String { "تعذّر تحديد الموقع. يمكنك البحث عن مدينة." }
    func placeSet(_ label: String) -> String { "الموقع: \(label)" }
    var grantHint: String { "في إعدادات النظام ← الخصوصية والأمان ← تسهيلات الاستخدام، فعِّل Önce Ezan." }
    var granted: String { "تم السماح. ستتوقف الموسيقى عند الأذان." }
    var settingsNotSaved: String { "تعذّر حفظ الإعدادات." }
    func loginItemFailed(_ reason: String) -> String { "تعذّر ضبط الفتح عند تسجيل الدخول: \(reason)" }
    var searchFailed: String { "تعذّر البحث. تحقق من اتصالك بالإنترنت." }

    var noticeNoPlace: String { "اختر موقعك لعرض الأوقات." }
    var choosePlace: String { "اختيار الموقع" }
    var noticePermission: String { "إيقاف الموسيقى يحتاج إلى إذن من macOS." }
    var noticePermissionDetail: String { "بدونه يُغلق الصوت فقط." }
    var allow: String { "السماح…" }
    func outputCannotFade(_ device: String) -> String {
        "\(device): لا يمكن خفض الصوت تدريجيًا هنا، لذا يُغلق عند الأذان."
    }
    func outputFixed(_ device: String) -> String { "\(device): لا يمكن تغيير مستوى صوت هذا المخرج من هنا." }
    var noOutput: String { "لم يُعثر على مخرج صوت." }

    var selectedPlace: String { "الموقع المختار" }
    var notChosenYet: String { "لم يُختر بعد" }
    var country: String { "البلد" }
    var timeZone: String { "المنطقة الزمنية" }
    var searchCity: String { "ابحث عن مدينة" }
    var searchPrompt: String { "اسم المدينة أو البلدة" }
    var searching: String { "جارٍ البحث…" }
    var noResults: String { "لا توجد نتائج" }
    var useMyLocation: String { "استخدم موقعي" }
    var locationPrivacy: String { "يُستخدم موقعك فقط لاختيار المكان الذي أنت فيه." }
    var turkeyDistricts: String { "تركيا: الولاية والقضاء" }
    var province: String { "الولاية" }
    var district: String { "القضاء" }
    var choose: String { "اختر" }
    var calculation: String { "طريقة الحساب" }
    var method: String { "الطريقة" }
    func recommended(_ name: String) -> String { "الموصى بها (\(name))" }
    var asrSchool: String { "حساب العصر" }
    var schoolStandard: String { "الجمهور (شافعي، مالكي، حنبلي)" }
    var schoolHanafi: String { "حنفي" }
    var methodFootnote: String {
        "الطريقة الموصى بها هي الأقرب إلى التقويم الرسمي للبلد. إذا اختلفت عن أوقات مسجدك فغيّرها من هنا."
    }

    var durations: String { "المدد" }
    var fadeDownTitle: String { "ينخفض الصوت قبل الأذان" }
    var quietTitle: String { "يبقى صامتًا" }
    var fadeUpTitle: String { "يعود الصوت" }
    var secondsUnit: String { "ث" }
    var minutesUnit: String { "د" }
    var decrease: String { "إنقاص" }
    var increase: String { "زيادة" }
    var music: String { "الموسيقى" }
    var pauseMusic: String { "إيقاف الموسيقى عند الأذان" }
    var pauseMusicDetail: String { "تُستأنف من حيث توقفت." }
    var calls: String { "المكالمات" }
    var respectCalls: String { "لا تغيّر شيئًا أثناء المكالمات" }
    var respectCallsDetail: String { "عندما يستخدم تطبيق الميكروفون لا يُخفض الصوت." }
    var tryNowDetail: String { "يعرض خلال 15 ثانية ما سيحدث." }
    func summary(down: Int, quiet: Int, up: Int) -> String {
        "ينخفض الصوت قبل الأذان بـ \(seconds(down)). عند الأذان يُغلق الصوت وتتوقف الموسيقى. "
            + "بعد \(minutes(quiet)) يعود خلال \(seconds(up))."
    }

    var language: String { "اللغة" }
    var systemLanguage: String { "لغة النظام" }
    var launchAtLogin: String { "الفتح عند تسجيل الدخول" }
    var showMenuBarIcon: String { "إظهار في شريط القائمة" }
    var showMenuBarIconDetail: String { "عند الإيقاف، افتح التطبيق من مجلد التطبيقات." }
    var activeTitle: String { "خفض الصوت عند الأذان" }
    var activeDetail: String { "عند الإيقاف لا يغيّر التطبيق شيئًا." }

    var version: String { "الإصدار" }
    var aboutText: String { "يخفض صوت الـ Mac ويوقف الموسيقى أثناء الأذان، ثم يعيدهما بعده." }
    var basedOn: String { "نسخة Mac من Önce Ezan الذي كُتب أولًا لـ Windows و Android." }
    var timesFrom: String { "الأوقات: Aladhan (aladhan.com)" }
    var openLogFolder: String { "فتح مجلد السجل" }
    var originalProject: String { "المشروع الأصلي" }

    // Arabic counts things in four ways: one, two, three to ten, and eleven or more.

    private func seconds(_ count: Int) -> String {
        counted(count, one: "ثانية واحدة", two: "ثانيتين", few: "ثوانٍ", many: "ثانية")
    }

    private func minutes(_ count: Int) -> String {
        counted(count, one: "دقيقة واحدة", two: "دقيقتين", few: "دقائق", many: "دقيقة")
    }

    private func counted(_ count: Int, one: String, two: String, few: String, many: String) -> String {
        switch count {
        case 1: one
        case 2: two
        case 3...10: "\(count) \(few)"
        default: "\(count) \(many)"
        }
    }
}
