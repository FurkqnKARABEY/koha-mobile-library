# Koha Mobil Kütüphane

Üniversite dönem sonu teslimi için hazırlanmış, Koha kütüphane sistemine bağlanabilen Flutter + Node.js tabanlı çalışan prototip.

## Proje amacı

Bu proje, mobil kullanıcıların Koha kataloğunda kitap araması yapabildiği ve demo kullanıcı ekranlarını inceleyebildiği güvenlik odaklı bir MVP/prototiptir. Gerçek Koha OPAC kitap arama ve detay akışı backend üzerinden çalışır. Rezervasyon, kullanıcı ödünçleri ve bildirimler prototip/demo kapsamındadır.

## Mimari

- Flutter Android uygulaması: `lib/`
- Node.js Express backend: `backend/`
- Koha bağlantısı: backend tarafında OPAC HTML fallback/prototype adapter
- Mobil uygulama doğrudan Koha secret veya OAuth bilgisi taşımaz.

Veri akışı:

`Flutter -> Backend /api/* -> Koha OPAC veya mock/prototype servis -> Flutter`

## Kullanılan teknolojiler

- Flutter / Dart
- Material 3
- Node.js
- Express
- Helmet
- CORS
- express-rate-limit
- Koha OPAC

## Çalışan özellikler

- Splash, demo giriş ve ana sayfa akışı
- Gerçek Koha OPAC üzerinden kitap arama
- Kitap detay ekranında Koha kayıt bilgilerini gösterme
- Backend kapalıysa kullanıcı dostu hata mesajları
- Mock modda kitap, ödünç ve bildirim verileri
- Debug modda API logları; release modda hassas response body loglanmaz

## Prototip/demo özellikler

- Demo giriş gerçek kimlik doğrulama yapmaz.
- Ödünçler ve bildirimler mock/prototype servis olarak sunulur.
- Rezervasyon ekranı gösterim amaçlıdır; gerçek Koha rezervasyon işlemi oluşturmaz.

## Kurulum

Flutter bağımlılıkları:

```bash
flutter pub get
```

Backend bağımlılıkları:

```bash
cd backend
npm install
```

`backend/.env.example` dosyasını örnek alarak kendi yerel `backend/.env` dosyanızı oluşturun. Gerçek secret değerleri yalnızca `.env` içinde kalmalıdır.

## Flutter çalıştırma

Android emulator için varsayılan backend adresi:

```text
http://10.0.2.2:3000/api
```

Çalıştırma:

```bash
flutter run
```

Farklı API adresi için:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api
```

## Backend çalıştırma

```bash
cd backend
npm run dev
```

Kontrol:

```bash
curl http://localhost:3000/api/health
curl "http://localhost:3000/api/books?q=Introduction"
```

## Koha bağlantısı

Backend `USE_MOCK_DATA=false` olduğunda Koha OPAC aramasını prototype/fallback adapter ile kullanır. Koha REST/OAuth için örnek yapı `backend/.env.example` içinde sahte değerlerle gösterilmiştir; gerçek bilgiler README veya mobil uygulamaya eklenmemelidir.

## Güvenlik yaklaşımı

- APK içine secret, parola, token veya OAuth client secret koyulmaz.
- Backend `.env` Git dışında tutulur.
- Release manifestte cleartext traffic kapalıdır.
- Debug/profile modlarında emulator geliştirme HTTP erişimi ayrı manifest ile sınırlandırılmıştır.
- `android:allowBackup=false` kullanılır.
- Express güvenlik başlıkları, body limit, kontrollü CORS ve rate limit içerir.
- Hata cevapları stack trace veya hassas detay döndürmez.

## MobSF için release APK üretimi

```bash
flutter build apk --release
```

Beklenen çıktı:

```text
build/app/outputs/flutter-apk/app-release.apk
```

MobSF öncesinde `.env`, keystore, token ve gerçek secret dosyalarının ZIP/APK dışında kaldığını tekrar kontrol edin.

## WCAG için yapılanlar

- Ekran metinleri Türkçe ve açık tutuldu.
- Boş, hata ve yükleniyor durumları kullanıcı dostu hale getirildi.
- Sadece renkle anlam verilmemesi için ikonlu rozetler kullanıldı.
- Buton ve kart dokunma alanları Material bileşenleriyle yeterli boyutta tutuldu.
- Form alanında label ve anlaşılır hint metni kullanıldı.

## Test

```bash
flutter analyze
flutter test
cd backend
npm test
```

## Bilinen sınırlamalar

- Gerçek kullanıcı kimlik doğrulaması yoktur.
- Rezervasyon Koha üzerinde işlem oluşturmaz.
- Ödünçler ve bildirimler gerçek Koha patron verisine bağlı değildir.
- OPAC HTML adapter prototip/fallback amaçlıdır; ileride Koha REST endpointleriyle genişletilebilir.
