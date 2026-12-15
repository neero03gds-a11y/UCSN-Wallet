# W-R001 – Többplatformos tárcaalap kiválasztása

[Coin ↔ Wallet](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/docs/hu/10_WALLET_KAPCSOLAT.md) · [Sprintek](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md) · [Kérdésjegyzék](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md) · [Változáskövetés](03_FEJLESZTESI_REND.md#sync)

2026-12-15 · PROPOSED · forráskód- és dokumentációalapú előszűrés; nincs fork, fordítás, biztonsági audit vagy tényleges UCSN-integrációs mérés.

> **2026-12-15 – Projektgazdai jóváhagyás (W08.2):** a javasolt sorrend elfogadva; Cake Wallet az elsődleges kiindulási alap, a tényleges integráció feltétele továbbra is a kompatibilitási és licencvizsgálat. A vizsgálat nem minősül igazolt kompatibilitásnak.

## Cél és döntési szempontok
A W08.1 és a projektgazda kiegészített kérése alapján az iOS, Android, macOS, Windows és Linux platformokra készülő egységes tárca felépítése meglévő, lehetőleg közös kódbázisból történjen. A fő cél a ténylegesen újraírandó kód és a külső szolgáltatásoktól való szükségtelen függés minimalizálása. A platformlista a felmérés célja; a végleges kiadási sorrend nyitott. A licenc és a helyi tulajdonosi rendelkezés feltételei előszűrési kritériumok.

## Szűkített lista

| Jelölt | Platformok (gyártói dokumentáció, forrás/kiadás) | Technológiai és licencmegfigyelés | Előzetes értékelés |
|---|---|---|---|
| Cake Wallet | iOS, Android, macOS, Windows, Linux | Flutter/Dart, közös cw_core, elkülönített lánccsomagok, MIT projektlicenc | 1. Elsődleges integrációs jelölt; külön új natív tárcatípus-hozzáadási útmutató |
| Stack Wallet | iOS, Android, macOS, Windows, Linux | Flutter/Dart, közös Wallet absztrakció, lánconkénti implementációk, GPL-3.0; helyi értesítési és tranzakciókövetési komponensek | 2. Erős tartalékjelölt; terjesztett származék GPL-kötelezettségeit, függőségeket és natív buildet külön ellenőrizni kell |
| Coin Wallet (CoinSpace) | iOS, Android, macOS, Windows, Linux, web, Tor | Vue webes felület, Electron/PhoneGap csomagolás, külön lánccsomagok, MIT projektlicenc; dokumentált szerverfüggő PIN-feloldás | 3. Széles platformlefedettség, de az UCSN önálló kulcs-/feloldási modelljéhez háttérszolgáltatás-függést kell felmérni és szükség esetén kiváltani |
| OneKey | iOS, Android, macOS, Windows, Linux, böngészőbővítmény | React Native/Electron, közös csomagok; a jelenlegi O-SSL licenc nem ad általános módosítási és terjesztési jogot | Kizárva a közvetlen kódátvételi jelöltlistáról külön engedély hiányában |

A Cake aktuális README-je nem sorolja fel mindenhol a Windows rendszert, de a [Windows build útmutató](https://github.com/cake-tech/cake_wallet/blob/86d9eb9003eecd3336e45f83207d7dd30162031e/docs/builds/WINDOWS.md) és a [hivatalos kiadások](https://github.com/cake-tech/cake_wallet/releases) igazolják a Windows-változatot; nem igazolt, hogy az összes verzió és láncfunkció minden platformon azonos. A Stack [fordítási dokumentációja](https://github.com/cypherstack/stack_wallet/blob/eb58d470bb2b31def8853ccdbd296141d3bd32dc/docs/building.md) natív függőségekkel számol. A Kaspium hivatalosan Android/iOS MIT Flutter projekt; DAG-referencia marad. Az Electrum, BlueWallet, Edge, Unstoppable, Sparrow, Trust Wallet Core és BDK korábbi szerepe változatlan (lásd a 02. jelöltlistát); nem igazolták ugyanennek az öt platformnak a teljes, közös alkalmazással való lefedését, vagy nem teljes tárcaalkalmazások.

## Funkcionális illeszkedés – Cake Wallet első vizsgálata

| UCSN igény | Meglévő komponens/referencia | Szükséges UCSN-kiegészítés |
|---|---|---|
| Főképernyő, egyenleg, előzmények, függő tranzakciók | Közös WalletBase, dashboard, transaction history, pending transaction | UCSN rendelkezésre álló/foglalt összeg, hálózati véglegességi állapot és gazdasági adatok |
| Létrehozás, import, helyreállítás, több tárca | WalletService, új tárca és helyreállítás nézetei, tárcalista, mentés | UCSN azonosító, cím-, kulcs- és aláírási szabvány, hálózati tárcalétrehozás; nem feltételezhető kulcsformátum-kompatibilitás |
| Küldés, QR, jutalékválasztás | Küldési nézet, QR-szkenner, előzetes tranzakció és díj, Money | UCSN tranzakcióformátum, jutalék- és teljes terhelés megjelenítése; igazolt hálózati elszámolás |
| Fogadás (W04.1–W04.3) | PaymentRequest URI/invoice parser, receive nézet; PayJoin mint külön protokoll referencia | A Fogadás menü kizárólag címzett, megosztott jutalékú kérelmet kezdeményez. Saját kérelem, üzenettovábbítás, két fél jóváhagyása és atomi elszámolás; ECO-R004 integráció nyitott |
| Névjegy, cím feloldása, saját profil | Címjegyzék, AddressResolverService, meglévő nézetek | UCSN cím–nyilvános profil összerendelés, státuszadatok, forrás- és dokumentumhivatkozások ([W03.23](01_OTLETJEGYZEK.md#w03-23)) |
| Hitelesítés, bizalmi index, vélemény | UI és kapcsolódási minták; nem igazolt kész megfelelő funkció | Két külön számlálás és szavazási folyamat W03.1–W03.8 szerint; hálózati bizonyíték |
| Gazdasági információ, visszaosztás, segélyezés | Egyenleg-, lista- és tranzakciós felületek | UCSN gazdasági állapot, referenciaforgalom, jogosultság, közösségi követelés/jóváírás és segélykérő profilok |
| Biztonság, PIN, biometria, mentés | auth, biometric_auth, backup, wallet service | Natív UCSN kulcskezelés illesztése, helyi önrendelkezés és minden platform biztonsági validálása |
| Értesítések | háttérszinkron; teljes, minden platformon működő UCSN push nem igazolt | Kérelmek és tranzakciók gyors üzenetcsatornája, értesítési adapterek, újraszinkronizálás; offline és platformfüggő korlátok |
| Ismétlődő/időzített utalások | Nem igazolt újrahasználható kész általános funkció | Tulajdonosi engedély, időzítés, aláírás és offline működés külön kutatandó; nincs külső rendelkezés |

A saját gazdasági szabályok és közösségi állapot hiteles forrása a hálózat. A meglévő tárca csak a felületet, általános tárca-infrastruktúrát és kompatibilis kriptográfiai komponenseket adhatja. Az alkalmazás eredeti többérmés és szolgáltatói funkciói nem szükségszerű UCSN-követelmények; eltávolításuk/letiltásuk költségét is vizsgálni kell.

## Javasolt kiválasztási kapu (későbbi külön jóváhagyással)
1. Egy rögzített stabil upstream verzió licencének, függőségeinek, platform-buildjeinek és alapvető helyi kulcs-/mentési funkcióinak ellenőrzése; Cake és Stack összevetése szükség szerint Coin Walletlel.
2. Az elvárt UCSN Wallet Core/API szerződés és a közös alkalmazás belső interfészeinek összeillesztése. Az első próba legyen minimális (teszthálózati egyenleg, cím, aláírt tranzakció létrehozása/küldése, hálózati állapot lekérdezése); ne módosítsa a gazdasági szabályokat.
3. Mérjük a módosított és új fájlokat, hozzáadott kézzel írt kódot, platformonkénti módosításokat és szükséges függőségeket/háttérszolgáltatásokat, valamint a fordítás és tesztek eredményét. Azonos funkciócsomag mellett hasonlítsuk össze. Kódmennyiségi százalékot mérés nélkül nem adunk.
4. A mérést követően projektgazdai döntés a végleges alapról. A jelen vizsgálat nem indít implementációt.

## Források és ellenőrzött kódhelyek (2026-12-15)
- Cake: [README](https://github.com/cake-tech/cake_wallet/blob/86d9eb9003eecd3336e45f83207d7dd30162031e/README.md), [MIT licenc](https://github.com/cake-tech/cake_wallet/blob/86d9eb9003eecd3336e45f83207d7dd30162031e/LICENSE.md), [új nem-EVM tárcatípus útmutató](https://github.com/cake-tech/cake_wallet/blob/86d9eb9003eecd3336e45f83207d7dd30162031e/docs/ADDING_NEW_WALLET_TYPES.md), [WalletBase](https://github.com/cake-tech/cake_wallet/blob/86d9eb9003eecd3336e45f83207d7dd30162031e/cw_core/lib/wallet_base.dart), [WalletService](https://github.com/cake-tech/cake_wallet/blob/86d9eb9003eecd3336e45f83207d7dd30162031e/cw_core/lib/wallet_service.dart), [PendingTransaction](https://github.com/cake-tech/cake_wallet/blob/86d9eb9003eecd3336e45f83207d7dd30162031e/cw_core/lib/pending_transaction.dart), [PaymentRequest](https://github.com/cake-tech/cake_wallet/blob/86d9eb9003eecd3336e45f83207d7dd30162031e/lib/utils/payment_request.dart), [AddressResolverService](https://github.com/cake-tech/cake_wallet/blob/86d9eb9003eecd3336e45f83207d7dd30162031e/lib/core/address_resolver/address_resolver_service.dart).
- Stack: [README](https://github.com/cypherstack/stack_wallet/blob/eb58d470bb2b31def8853ccdbd296141d3bd32dc/README.md), [GPL licenc](https://github.com/cypherstack/stack_wallet/blob/eb58d470bb2b31def8853ccdbd296141d3bd32dc/LICENSE), [Wallet absztrakció](https://github.com/cypherstack/stack_wallet/blob/eb58d470bb2b31def8853ccdbd296141d3bd32dc/lib/wallets/wallet/wallet.dart), [TransactionNotificationTracker](https://github.com/cypherstack/stack_wallet/blob/eb58d470bb2b31def8853ccdbd296141d3bd32dc/lib/services/transaction_notification_tracker.dart), [kiadások](https://github.com/cypherstack/stack_wallet/releases).
- CoinSpace: [README](https://github.com/CoinSpace/CoinSpace/blob/a2655e5435b76508948d695de130bb24c889210d/README.md), [MIT licenc](https://github.com/CoinSpace/CoinSpace/blob/a2655e5435b76508948d695de130bb24c889210d/LICENSE), [web csomag](https://github.com/CoinSpace/CoinSpace/blob/a2655e5435b76508948d695de130bb24c889210d/web/package.json), [server csomag](https://github.com/CoinSpace/CoinSpace/blob/a2655e5435b76508948d695de130bb24c889210d/server/package.json), [PIN-feloldás leírása](https://support.coin.space/hc/en-us/articles/115001633607-Why-do-I-need-a-passphrase-and-a-PIN).
- OneKey: [README](https://github.com/OneKeyHQ/app-monorepo/blob/ef950d29d0f9fa41930397dbf4b675d24d14b1f2/README.md), [O-SSL licenc](https://github.com/OneKeyHQ/app-monorepo/blob/ef950d29d0f9fa41930397dbf4b675d24d14b1f2/LICENSE.md); a licencet a projekt ténylegesen átvenni kívánt verzióján és függőségein külön ellenőrizni kell.
- [Kaspium](https://github.com/azbuky/kaspium_wallet); [BlueWallet](https://github.com/BlueWallet/BlueWallet); [Electrum](https://github.com/spesmilo/electrum).

A forráshelyek megléte és a dokumentációból ismert funkciók nem jelentenek bizonyított UCSN-kompatibilitást, biztonsági megfelelést vagy azonos platformonkénti működést.
