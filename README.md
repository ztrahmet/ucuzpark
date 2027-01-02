# UcuzPark

An Android app that finds the cheapest İSPARK car park near your destination in
Istanbul. Choose where you are going, when you arrive and how long you will
stay, and it ranks the car parks nearby by estimated price.

> UcuzPark is an independent app and not affiliated with İBB or İSPARK. Prices are
> estimates.

## Features

- Destination by name, on the map, near you, or a recent one
- Car parks as prices on the map and as a list, cheapest or nearest first
- One ruler for arrival and stay, and a circle for the distance
- What each length of stay costs, free spaces, opening hours, monthly prices and
  directions
- Half prices for drivers who go on by public transport ("Park Et Devam Et")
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
  app/           Start-up
  data/          APIs, database, repositories
  domain/        Models, prices, opening hours, order of results
  l10n/          Texts in English and Turkish
  presentation/  The map, the sheet with its pages, and their cubits
```

## Data and licences

- Car parks: [İBB Açık Veri Portalı](https://data.ibb.gov.tr/license). Atıf 4.0
  Uluslararası (CC BY 4.0) kapsamında lisanslanan kamu sektörü bilgilerini
  içerir.
- Map: [OpenFreeMap](https://openfreemap.org),
  © [OpenMapTiles](https://www.openmaptiles.org)
- Map and places: ©
  [OpenStreetMap contributors](https://www.openstreetmap.org/copyright)
- Place search: [Photon](https://photon.komoot.io)
- Font: [Onest](https://github.com/googlefonts/onest), SIL Open Font License
- Code: [MIT License](LICENSE)
