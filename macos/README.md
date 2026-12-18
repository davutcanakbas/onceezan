# Önce Ezan — Mac

Ezan okunurken Mac'in sesini kısar ve şarkıyı durdurur; ezan bitince şarkı kaldığı yerden, ses eski seviyesinden devam eder.

[Önce Ezan](https://github.com/davutcanakbas/onceezan)'ın Mac sürümüdür. Vakit hesabı, il/ilçe listesi ve davranış Windows sürümünden alınmıştır.

<img src="Resources/AppIcon-preview.png" width="96" alt="Önce Ezan simgesi">

## Ne yapar

- Ezandan 5 saniye önce ses yavaşça azalır; ezan anında sıfıra iner ve şarkı durur.
- 2 dakika sonra şarkı devam eder, ses 5 saniyede eski seviyesine çıkar. Üç süre de ayarlardan değişir.
- Beş vaktin her biri ayrı açılıp kapatılır; sıradaki ezan bir kereliğine atlanabilir.
- Bir görüşme sürerken (bir uygulama mikrofonu kullanıyorsa) sese dokunmaz.

### Her ülke

- Şehir aranarak seçilir (Apple'ın yer araması; Türkçe, Arapça ya da Latin harfleriyle yazılabilir) ya da "Konumumu kullan" ile bulunur. Türkiye için 81 il ve 973 ilçenin listesi de durur.
- Saatler seçilen yerin kendi saatiyle gösterilir ve uygulanır; Mac başka bir saat diliminde olsa da.
- Hesap yöntemi ülkeye göre önerilir: Türkiye, Kıbrıs, Azerbaycan → Diyanet; Suudi Arabistan → Ümmü'l-Kurâ; BAE → Dubai; Kuveyt, Katar, Ürdün, Mısır, İran, Fas, Cezayir, Tunus, Fransa, Portekiz, Rusya kendi yöntemleriyle; listede olmayan ülkelerde (Avrupa'nın çoğu) Dünya İslam Birliği. 22 yöntemden biri elle de seçilebilir. İkindi için iki hesap vardır (cumhur ve Hanefi).
- Vakitler internetten alınır ([Aladhan](https://aladhan.com)). İnternet yoksa aynı yöntemle Mac'te hesaplanır.

### Diller

Türkçe, English, العربية (sağdan sola), Deutsch, Français. Mac'in dili kullanılır; Genel sayfasından değiştirilir.

### Menü çubuğu ve pencere

- Menü çubuğundaki simgeye tıklayınca açılan panelde uygulamanın tamamı vardır: sıradaki ezan ve kalan süre, günün beş vakti ve anahtarları, "Şimdi dene", "Sonrakini atla" ve ayar sayfaları.
- Aynı sayfalar bir pencerede de açılır: Bugün, Konum, Ses, Genel, Hakkında. Pencere açıkken uygulama Dock'ta görünür; kapatınca menü çubuğunda çalışmaya devam eder.
- Uygulama elle açılınca pencere gelir; oturum açılışında Mac kendisi açtığında yalnızca menü çubuğunda durur.
- Simge menü çubuğundan kaldırılabilir (Genel → "Menü çubuğunda göster"); o zaman uygulama Uygulamalar klasöründen açılır.

## Kurulum

Gereken: macOS 14.2 veya üstü, Xcode 26 veya üstü (Swift 6.2).

```bash
scripts/build-app.sh
```

`build/Önce Ezan.app` oluşur. Uygulamalar klasörüne taşı ve aç; ilk açılışta yerini seç.

## İzinler

İkisi de isteğe bağlıdır.

- **Erişilebilirlik** — şarkıyı durdurmak için uygulama klavyedeki oynat/duraklat tuşuna basar; macOS buna ancak bu izinle izin verir. İzin yoksa ezanda yalnızca ses kapanır.
- **Konum** — yalnızca bulunduğun yeri seçmek için. Türkiye'de en yakın ilçe seçilir ve vakit sorgusunda ilçe merkezinin koordinatı kullanılır. Başka ülkelerde koordinat yaklaşık 1 km'ye yuvarlanır; saklanan ve vakit sorgusunda gönderilen bu yuvarlanmış değerdir.

## Bilinen sınırlar

- Oynat/duraklat tuşu macOS'un "şu an çalan" saydığı programa gider. Ses veren program bir oynatıcı değilse (oyun gibi) tuş başka bir oynatıcıyı başlatabilir; uygulama bunu fark edip tuşa geri basar, ama Müzik uygulaması açılmış olabilir. Böyle bir durumda "Ezanda şarkıyı durdur" kapatılabilir.
- Tarayıcılar durdurulduktan sonra ses çıkışını yaklaşık 10 saniye açık tutar; uygulama tuşun işe yarayıp yaramadığına 14 saniye sonra karar verir.
- Ses seviyesi değiştirilemeyen çıkışlarda (bazı HDMI ekranlar, ses kartları) ses yavaşça azalmaz, ezan anında doğrudan kapatılır.
- Şehir adları Apple'dan Mac'in diliyle gelir; uygulamanın dili başka seçilmişse ad o dile çevrilmez.
- Önerilen yöntem ülkenin resmî takvimine en yakın olandır, aynısı olmayabilir. Camindeki saatlerden farklıysa Konum sayfasından yöntemi değiştir.

## Geliştirme

```bash
swift test
```

Gerçek bir ezanı beklemeden denemek için uygulama şu seçeneklerle açılabilir (`build/Önce Ezan.app/Contents/MacOS/OnceEzan …`):

| Seçenek | Ne yapar |
| --- | --- |
| `--test-window 3 10` | 3 saniye sonra başlayan, 10 saniye sessiz kalan sahte bir ezan |
| `--preview` | Açılışta "Şimdi dene" |
| `--lang tr\|en\|ar\|de\|fr` | Ayar ne olursa olsun bu dille açılır |
| `--pane today\|location\|sound\|general\|about` | Açılacak sayfa |
| `--no-window` | Oturum açılışındaki gibi yalnızca menü çubuğunda açılır |
| `--snapshot dosya.png` | Pencerenin resmini kaydeder ve kapanır |
| `--snapshot-panel dosya.png` | Menü çubuğu panelinin resmini kaydeder ve kapanır (`--panel-settings` ile ayar sayfaları) |
| `--search metin --choose-first` | Şehir aramasına bunu yazar ve ilk sonucu seçer |
| `--hide-symbol-after 3` | 3 saniye sonra "Menü çubuğunda göster"i kapatır |
| `--key-permission on\|off` | Sayfalar oynat/duraklat iznini var ya da yok gibi gösterir |
| `--say metin` | Bir düğmenin yanıtı gibi bu metni gösterir |
| `--sound-report` | Bu Mac'te sesle ilgili neyi görebildiğini yazar ve kapanır |

`ONCEEZAN_HOME=/bir/klasör` verilirse ayarlar ve günlük o klasörde tutulur; kendi ayarlarına dokunulmaz. Böyle bir deneme çalışmasının pencereleri yalnızca ikinci ekranda, öbür uygulamaların arkasında açılır ve klavyeyi almaz.

Ayarlar ve günlük: `~/Library/Application Support/OnceEzan/`.
