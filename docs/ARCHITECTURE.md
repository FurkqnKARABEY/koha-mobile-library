# Mimari

Koha Mobil Kütüphane, üniversite dönem sonu teslimi için hazırlanmış çalışan bir prototiptir.

## Bileşenler

- Flutter Android uygulaması: kullanıcı arayüzü, ekran akışları ve API istemcisi.
- Node.js backend: mobil istemci ile Koha/mock servisleri arasında güvenli ara katman.
- Koha OPAC adapter: gerçek katalog araması için prototype/fallback adapter.

## Veri akışı

1. Flutter `ApiService` ile backend `/api/*` endpointlerine istek atar.
2. Backend mock modda JSON dosyalarından yanıt verir.
3. Koha modunda kitap araması ve detay bilgisi Koha OPAC üzerinden alınır.
4. Rezervasyon, ödünçler ve bildirimler prototip kapsamındadır.

## Sınırlar

Mobil uygulama Koha secret, OAuth client secret veya token taşımaz. Bu bilgiler yalnızca backend ortam değişkenlerinde tutulmalıdır.
