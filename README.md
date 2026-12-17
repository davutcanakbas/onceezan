# Önce Ezan

Kafedeki bilgisayarda ezandan 5 saniye önce sesi azaltır. Ezan anında şarkıyı durdurur. Ezan bitince 5 saniyede eski sesine çıkar. Şarkıyı durduramazsa bilgisayarın sesini kapatır.

Uygulama saatın yanındaki gizli simgelerde, arkada çalışır.

## İşletmeye kurmak

1. `paketle.bat` dosyasını çalıştır. Bu, `dist\onceezan_setup.exe` dosyasını hazırlar.
2. O dosyayı işletmenin bilgisayarına kopyala.
3. İşletmede `onceezan_setup.exe` dosyasına çift tıkla. Yönetici istemez.

Pencere açılınca **Konumumu kullan** de. Windows konum izni sorarsa izin ver. İzin verilmezse il ve ilçe seç. **Kaydet**'e bas.

Simge, saatin yanındaki yukarı bakan oka tıklayınca görünür. Pencereyi kapatmak uygulamayı kapatmaz; arkada kalır. Tamamen çıkmak için simgeye sağ tıklayıp **Çıkış** de.

**Şimdi dene** sesin nasıl azalıp açılacağını dinletir. Yaklaşık 15 saniye sürer.

## Ne zaman

Varsayılan:

- Ezandan **5 saniye** önce ses azalır.
- Ezan anında şarkı durur. Varsayılan **4 dakika**, ezan bitsin diye. Daha uzun dursun dersen bunu değiştirirsin.
- Ezan bitince ses **5 saniyede** eski haline çıkar.

Sabah, öğle, ikindi, akşam ve yatsı ayrı ayrı kapatılabilir. Güneş vakti ezan değildir, listede yoktur.

Vakitler Diyanet yöntemiyle hesaplanır. İnternet varsa o ayın cetveli bir kez indirilir. İnternet yoksa aynı hesap bilgisayarda yapılır. Resmi cetvelle fark çoğu zaman bir dakikayı geçmez.

Bilgisayar saati doğru olmalı. Saat dilimi Türkiye (UTC+3) olsun.

## Bilgisayarda kendin çalıştırmak

Windows 10 veya 11 ve Python 3.12 gerekir.

```bat
python -m venv .venv
.venv\Scripts\python -m pip install -r requirements.txt
.venv\Scripts\pythonw OnceEzan.pyw
```

Ayarlar `%APPDATA%\OnceEzan\ayarlar.json` içindedir. Bir sorun olursa aynı klasördeki `onceezan.log` dosyasına bak.

## Android

Telefonda aynı işi yapan sürüm `dist\OnceEzan.apk` dosyasıdır. Play Store gerekmez; siteye bu dosyayı koyup indirten kişiye şunu söyle:

1. APK'yı indirip aç.
2. Bilinmeyen uygulamalara bu kaynaktan izin ver.
3. İl ve ilçe seç, **Kaydet**'e bas.
4. Bildirim, tam zamanlı alarm ve bildirim erişimini aç. Bildirim erişimi mesajları okumaz; yalnızca çalan müziği durdurur.
5. Telefonun saati ve saat dilimi doğru olsun.

Uygulamanın internet izni yoktur. Vakitler telefonda hesaplanır. Konum izni isteğe bağlıdır; verilmezse il ve ilçe yeter.
