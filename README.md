# UcuzPark

An Android app that finds the cheapest İSPARK car park near your destination in
Istanbul. Choose where you are going, when you arrive and how long you will
stay, and it ranks the car parks nearby by estimated price.

> This is an unofficial app. It is not made, approved or supported by İBB or
> İSPARK. Prices are estimates.

## Features

- Destination by name, on the map, from your location, or a recent one
- Results as a list or on a map, cheapest first, that follow every change of
  arrival, stay and distance
- Full tariff, free spaces, opening hours and directions
- Last results available offline
- English and Turkish, light and dark theme

## Run it

You need [fvm](https://fvm.app), the Android SDK, and JDK 17 or newer.

```sh
fvm install
fvm flutter pub get
fvm flutter run
```

Run the tests with `fvm flutter test`. They do not use the network.

## Structure

```
lib/
  app/           Start-up, routes, theme
  data/          APIs, database, repositories
  domain/        Models, prices, opening hours, ranking
  l10n/          Texts in English and Turkish
  presentation/  Screens with their Blocs
```

## Data and licences

- Car parks: [İBB Açık Veri Portalı](https://data.ibb.gov.tr/license). Atıf 4.0
  Uluslararası (CC BY 4.0) kapsamında lisanslanan kamu sektörü bilgilerini
  içerir.
- Map and places: ©
  [OpenStreetMap contributors](https://www.openstreetmap.org/copyright)
- Place search: [Photon](https://photon.komoot.io)
- Code: [MIT License](LICENSE)
