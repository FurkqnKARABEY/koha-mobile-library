# Güvenlik

## Mobil uygulama

- APK içinde gerçek secret, parola, token veya OAuth client secret bulunmamalıdır.
- API adresi `--dart-define=API_BASE_URL=...` ile değiştirilebilir.
- Debug API logları yalnızca `kDebugMode` altında çalışır.
- Release Android manifestte `android:allowBackup=false` ve `android:usesCleartextTraffic=false` kullanılır.

## Backend

- `.env` dosyası Git dışında tutulur.
- Secret değerleri loglanmaz.
- Health endpoint hassas URL veya credential döndürmez.
- Helmet güvenlik başlıkları aktiftir.
- JSON body limiti `100kb` olarak sınırlandırılmıştır.
- CORS kontrollü origin listesiyle çalışır.
- Rate limit temel koruma sağlar.
- Hata cevapları stack trace içermez.

## Koha

Koha OAuth bilgileri yalnızca backend ortam değişkenlerinden okunmalıdır. Token alma yardımcısı tokenı bellekte cache eder ve token/client secret değerlerini loglamaz.

## MobSF notları

MobSF taraması öncesinde release APK üretilmeli ve `.env`, keystore, gerçek token veya secret içeren dosyaların teslim paketine girmediği kontrol edilmelidir.

## Release imzalama

Release build debug sertifikasına bağlanmaz. Gerçek imzalı APK üretmek için yerel makinede bir upload/release keystore oluşturulmalı ve `android/key.properties` dosyası hazırlanmalıdır. Bu dosya ve keystore `.gitignore` kapsamındadır.

Keystore oluşturma komutu örneği:

```bash
keytool -genkeypair -v -keystore android/koha-mobile-upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias <yerel_alias>
```

`android/key.properties.example` dosyasını örnek alarak `android/key.properties` oluşturun. Gerçek parola veya alias değerlerini repoya eklemeyin.
