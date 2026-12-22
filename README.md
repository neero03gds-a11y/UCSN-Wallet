# UCSN-Wallet

<p align="center">
  <img src="docs/images/UCSN-Coin_rez-cian.png" alt="UCSN-Coin – a Föld körül kezet fogó alakok réz domborműből ciánkék digitális rajzba váltanak" width="360">
</p>

**Egységes Wallet-prototípus · Unified Wallet prototype**

A közös fejlesztési ág a `prototype`. A fizetés, fogadás, helyreállítás és az asztali build ugyanebből a forrásból működik. The canonical development branch is `prototype`. [Wallet source](integration/cake) · [Coin 389dab91](https://github.com/neero03gds-a11y/UCSN-Coin/tree/389dab917288d2a39a0ba030c8bdf38c3a75bc33)

[Az egységes verzió tesztjegyzőkönyve · Unified prototype test results](integration/cake/checks/merchant_qr/2026-12-22-unified-prototype.json)

## Magyar

[A tárca funkciói és a bolti fizetési próbák](docs/hu/FUNKCIOK.md)

[Első helyi fizetési próba](docs/hu/09_HELYI_FIZETESI_PROBA.md) · [Forráskód](integration/cake)

[Wallet-sprintek](docs/hu/05_SPRINTEK.md) · [Wallet-kérdések](docs/hu/06_KERDESEK.md) · [Coin ↔ Wallet](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/docs/hu/10_WALLET_KAPCSOLAT.md) · [Platformvizsgálat](https://github.com/neero03gds-a11y/UCSN-Wallet/blob/main/docs/hu/04_TOEBBPLATFORMOS_TARCAALAP_VIZSGALAT.md) · [Coin-sprintek](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md) · [Coin-kérdések](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md) · [Változáskövetés](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/workflows/ucsn-peer-docs.yml)

Az [UCSN-próbatárca](docs/hu/10_UCSN_PROBATARCA.md) a Cake Wallet 6.6.1 fejlesztői változatában érhető el. A 20 helyi teszt sikerült. A [Coin](https://github.com/neero03gds-a11y/UCSN-Coin) pénzügyi kódjával 18 utalás foglalását, terhelését és jóváírását ellenőriztük helyben. A tesztkulcsok nyilvánosak. A [WS03 tartós próbatárcáiban](docs/hu/11_TARTOS_PROBATARCAK.md) külön saját kulcs, jelmondatos mentés és helyi próbaaláírás működik. Az S05 próbák a rögzített Coin csomópontjain ellenőrzik a foglalást, a végleges nyugtát és az egyszeri jóváírást.

- [Cake Wallet integrációs sprint](docs/hu/07_CAKE_INTEGRACIOS_SPRINT.md) · [Közös próba a Coinnal](docs/hu/07_CAKE_INTEGRACIOS_SPRINT.md#coin)
- [W-R002 · Részletes kompatibilitási vizsgálat](docs/hu/08_CAKE_KOMPATIBILITAS.md) · [66 vizsgált fájl](docs/W-R002_Cake_Wallet.csv)
- [Ötlet- és követelményjegyzék](docs/hu/01_OTLETJEGYZEK.md)
- [Technológiai jelöltek](docs/hu/02_TECHNOLOGIAI_JELOLTEK.md)
- [Dokumentációs és fejlesztési rend](docs/hu/03_FEJLESZTESI_REND.md)
- [Irányadó UCSN-Coin dokumentáció](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/docs/hu/09_AKTUALIS_FORRASOK.md)

## English

[First local payment trial](docs/en/09_LOCAL_PAYMENT_TRIAL.md) · [Source code](integration/cake)

[Wallet sprints](docs/en/05_SPRINTS.md) · [Wallet questions](docs/en/06_QUESTIONS.md) · [Coin ↔ Wallet](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/docs/en/10_WALLET_INTEGRATION.md) · [Platform study](https://github.com/neero03gds-a11y/UCSN-Wallet/blob/main/docs/en/04_MULTIPLATFORM_WALLET_BASE_ASSESSMENT.md) · [Coin sprints](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md) · [Coin questions](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md) · [Change tracking](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/workflows/ucsn-peer-docs.yml)

The [UCSN trial wallet](docs/en/10_UCSN_TRIAL_WALLET.md) is available in the Cake Wallet 6.6.1 debug build. All 20 local tests passed. We verified hold, debit and credit for 18 offline payments against [Coin](https://github.com/neero03gds-a11y/UCSN-Coin) financial code. The fixture keys are public. The [WS03 persistent trial wallets](docs/en/11_PERSISTENT_TRIAL_WALLETS.md) support individual keys, passphrase-protected backup and local proof of possession. The S05 tests run against the pinned Coin nodes and verify the hold, final receipt and single credit.

- [Cake Wallet integration sprint](docs/en/07_CAKE_INTEGRATION_SPRINT.md) · [Joint trial with Coin](docs/en/07_CAKE_INTEGRATION_SPRINT.md#coin)
- [W-R002 · Detailed compatibility assessment](docs/en/08_CAKE_COMPATIBILITY.md) · [66 inspected files](docs/W-R002_Cake_Wallet.csv)
- [Ideas and requirements register](docs/en/01_IDEA_REGISTER.md)
- [Technology candidates](docs/en/02_TECHNOLOGY_CANDIDATES.md)
- [Documentation and development policy](docs/en/03_DEVELOPMENT_POLICY.md)
- [Governing UCSN-Coin documentation](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/docs/en/09_CURRENT_SOURCES.md)

License: MIT for original project materials (see LICENSE); third-party materials retain their own licenses. Hungarian is the primary working language; English mirrors the Hungarian content.
