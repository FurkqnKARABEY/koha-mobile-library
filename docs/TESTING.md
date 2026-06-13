# Test

## Flutter

```bash
flutter pub get
dart format .
flutter analyze
flutter test
```

Widget testleri splash, demo giriş ve ana sayfa seçeneklerini kontrol eder.

## Backend

```bash
cd backend
npm install
npm test
```

Backend testleri health endpointini, kitap aramayı ve tutarlı JSON hata yapısını kontrol eder.

## Manuel doğrulama

1. Backend çalıştırılır.
2. Android emulator açılır.
3. Uygulama `flutter run` ile başlatılır.
4. Demo giriş yapılır.
5. Kitap Ara ekranında `Introduction` aranır.
6. Gerçek Koha kaydı ve kitap detay ekranı kontrol edilir.

## Release build

```bash
flutter build apk --release
```

Çıktı yolu:

```text
build/app/outputs/flutter-apk/app-release.apk
```
