# İSPARK API responses

Unchanged responses of the İBB open data API, so that tests never call the
network.

| File | Why it is here |
|---|---|
| `list.json` | The full list, including hours that cross midnight |
| `detail_3068.json` | Ordinary 24-hour car park |
| `detail_2147.json` | 60 free minutes, so the first range is "1-2 Saat" |
| `detail_1913.json` | First range starts in minutes: "25 Dk-1 Saat" |
| `detail_1912.json` | Bus prices only |
| `detail_2216.json` | Truck and van prices only |
| `detail_2449.json` | A price per vehicle type |
| `detail_1303.json` | "Etkinlik" (event) price, no update time |
| `detail_2430.json` | First range is "0-2 Saat" |
| `detail_1133.json` | "Tam Gün" (full day) price only, no update time |
| `detail_315.json` | No "8-12 Saat" range, no update time |
| `detail_unknown_id.json` | The record the API sends for an id that does not exist |

Source: [İBB Açık Veri Portalı](https://data.ibb.gov.tr/license).
Atıf 4.0 Uluslararası (CC BY 4.0) kapsamında lisanslanan kamu sektörü
bilgilerini içerir.
