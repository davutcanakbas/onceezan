# Önce Ezan

Ezandan 5 saniye önce ses azalır. Ezan anında şarkı durur. Bitince 5 saniyede eski sesine döner. Şarkı durmazsa bilgisayarın sesi kapanır.

Windows, Android ve Mac'te arkada çalışır.

## Windows

`paketle.bat` çalışınca `dist\onceezan_setup.exe` çıkar. Onu kur. Yönetici istemez.

1. **Konumumu kullan** de. Windows izin isterse ver. Vermezsen il ve ilçe seç.
2. **Kaydet**'e bas.

Simge saatin yanındaki yukarı oktadır. Pencereyi kapatmak uygulamayı kapatmaz. Çıkmak için simgeye sağ tıkla, **Çıkış** de.

**Şimdi dene**, sesin nasıl değişeceğini 15 saniyede gösterir.

## Süreler

- Ezandan 5 saniye önce ses azalır.
- Şarkı 2 dakika durur. Süreyi 1 ile 30 dakika arasında değiştirirsin.
- Sonra ses 5 saniyede eski haline çıkar.

Sabah, öğle, ikindi, akşam ve yatsı. Güneş vakti yok. İstemediğin vakti kapatabilirsin.

Vakitler Diyanet hesabıyla bulunur. İnternet varsa o ayın listesi bir kez iner. Yoksa bilgisayar hesaplar. Diyanet listesiyle fark çoğu zaman bir dakikayı geçmez.

Saat doğru olmalı. Saat dilimi Türkiye.

## Kaynaktan çalıştırmak

Windows 10 veya 11, Python 3.12.

```bat
python -m venv .venv
.venv\Scripts\python -m pip install -r requirements.txt
.venv\Scripts\pythonw OnceEzan.pyw
```

Ayarlar `%APPDATA%\OnceEzan\ayarlar.json` dosyasında. Bir sorun olursa aynı klasördeki `onceezan.log` dosyasına bak.

## Android

`dist\OnceEzan.apk` dosyasını telefona kur. Play Store gerekmez.

1. APK'yı aç.
2. Bu kaynaktan yüklemeye izin ver.
3. İl ve ilçe seç, **Kaydet**'e bas.
4. Bildirim, tam zamanlı alarm ve bildirim erişimini aç.

Çalan şarkıyı durdurur, bitince devam ettirir. İnternet kullanmaz. Konum şart değil.

## Mac

macOS 14.2 veya üstü. Kaynak `macos` klasöründedir. Xcode 26 gerekir.

```bash
cd macos
scripts/build-app.sh
```

`build/Önce Ezan.app` çıkar. Uygulamalar klasörüne taşı ve aç.

1. Şehrini ara ya da **Konumumu kullan** de.
2. Şarkının durması için Erişilebilirlik iznini ver. Vermezsen yalnızca ses kapanır.

Simge menü çubuğundadır. Türkiye dışında da çalışır, hesap yöntemi ülkeye göre seçilir. Türkçe, İngilizce, Arapça, Almanca ve Fransızca. Ayrıntılar `macos/README.md` dosyasında.
