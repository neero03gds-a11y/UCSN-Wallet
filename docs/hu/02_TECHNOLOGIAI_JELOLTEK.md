# Technológiai jelöltek

[Irányadó W08.2 döntés](01_OTLETJEGYZEK.md#w08-2) · [Kompatibilitási próba](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q65) · [Platformok](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q70)

2026-12-14 · PROPOSED · előzetes ötletlista; nincs forkolás vagy kompatibilitási mérés.

| Jelölt | Vizsgálandó felhasználás |
|---|---|
| [Cake Wallet](https://github.com/cake-tech/cake_wallet) | Elsődleges vizsgálati jelölt; Flutter/Dart, több lánc, moduláris felület; esetleges cw_ucsn adapter |
| [Stack Wallet](https://github.com/cypherstack/stack_wallet) | W-R001: erős, ötplatformos Flutter tartalék; GPL-3.0 |
| [Coin Wallet](https://github.com/CoinSpace/CoinSpace) | W-R001: széles platformlefedettség, MIT; szerverfüggőség vizsgálandó |
| [OneKey](https://github.com/OneKeyHQ/app-monorepo) | W-R001: közvetlen kódátvételhez kizárva jelenlegi licenc alapján, külön engedély hiányában |
| [Kaspium](https://github.com/azbuky/kaspium_wallet) | DAG-hálózati tárcakezelés, Natrium-alapú Flutter felület |
| [Electrum](https://github.com/spesmilo/electrum) | Python diagnosztikai/prototípus tárca, Bitcoin-specifikus részek cseréje |
| [Edge](https://github.com/EdgeApp/edge-core-js) | Moduláris többhálózatos motor és adapterezés |
| [Unstoppable Wallet](https://github.com/horizontalsystems/unstoppable-wallet-android) | Natív mobil felület és architektúra |
| [BlueWallet](https://github.com/BlueWallet/BlueWallet) | Mobil felület, Bitcoin tárcafunkciók |
| [Sparrow](https://github.com/sparrowwallet/sparrow) | Asztali tárcafelület és tranzakciós eszközök |
| [Trust Wallet Core](https://github.com/trustwallet/wallet-core) | Többláncos kriptográfiai motor és új lánc adapterezése |
| [Bitcoin Dev Kit](https://github.com/bitcoindevkit/bdk) | Kulcs- és Bitcoin-tranzakciós minták; nem natív UCSN motor |

- Átvehetőként vizsgálandó: UI, kulcstárolás, mentés, QR, címjegyzék, helyi védelem; biztonsági és licencellenőrzéssel.
- Saját UCSN-illesztés: címzés, aláírt tranzakcióformátum, hálózati kapcsolat, konszenzusbizonyíték ellenőrzése, gazdasági állapot és segélyezés.
- Lehetséges architektúra: felület → közös tárcafunkciók → UCSN Wallet Core/adapter → UCSN API/SDK → UCSN-Coin hálózat. A gazdasági motor a hálózaton marad.
- Cake Wallet és Flutter elsődleges vizsgálati irány, nem jóváhagyott végleges technológia. Az SDK kezdetben a tárcarepó része lehet; később külön tároló mérlegelhető.
- Később: pontos verziók, upstream licencek, függőségek, platformtámogatás, kulcskezelési kompatibilitás, karbantarthatóság és tényleges kódújrahasználat ellenőrzése. Harmadik fél kódja nem válik automatikusan MIT-licencűvé.

2026-12-15: [W-R001 – Többplatformos tárcaalap vizsgálata](04_TOEBBPLATFORMOS_TARCAALAP_VIZSGALAT.md) – előzetes forráskód-alapú összehasonlítás, Cake továbbra is elsődleges jelölt.
