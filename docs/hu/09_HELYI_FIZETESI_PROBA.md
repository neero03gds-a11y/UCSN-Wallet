# WS02 · Első helyi fizetési próba

2026-12-15 · [English](../en/09_LOCAL_PAYMENT_TRIAL.md) · [Döntés](01_OTLETJEGYZEK.md#w08-4) · [Sprint](05_SPRINTEK.md#ws02) · [Forráskód](../../integration/cake)

**A két teszttárca közötti utalás helyi eredménye egyezik a [Coin referenciaesetével](https://github.com/neero03gds-a11y/UCSN-Coin/blob/861e11966331caf6d7cc8c2d4c88b8dd1b0d323c/simulations/computational/system_lab/test_wallet_baseline.py).** A tárca külön futott. A Coin laborja maga ír alá, a Wallet helyi próbája nem készít aláírást és nem küld adatot. A fejlesztés így folytatható a hálózattal párhuzamosan.

## Mit lát a tesztelő?

Az „UCSN • Helyi próba” képernyőn A és B között lehet váltani. Az induló összeg mindkét oldalon 0,90000000 UCSN. Az alapbeállítás 0,00100000 UCSN utalás, 0,50% jutalék és nulla külön üzemeltetési díj. Az „Előnézet” után a tesztelő jóváhagyhatja a foglalást, majd a másik tárcán is megfigyelheti a függő beérkezést. A „Jóváírás szimulálása” lépteti a helyi állapotot. Ez a gomb kizárólag tesztvezérlő. A normál utalás fogadójától nem kell jóváhagyás.

| 2. művelet, atomokban | A elkölthető | A foglalt | B elkölthető | B függő beérkezés |
|---|---:|---:|---:|---:|
| Indulás és előnézet | 90 000 000 | 0 | 90 000 000 | 0 |
| Foglalás | 89 899 500 | 100 500 | 90 000 000 | 100 000 |
| Jóváírás | 89 899 500 | 0 | 90 100 000 | 0 |
| Ismételt jóváírás, majd késői foglalási jelzés | 89 899 500 | 0 | 90 100 000 | 0 |

A Coin-próbából a nyitó és záró összegeket, a 100 000 atomos átutalást, az 500 atomos jutalékot és az egyszeri fogadói jóváírást vettük át. A köztes képernyőállapot és az ismételt jelzés helyi próba. A másik választható 0,25% csak tesztérték. Az alkalmazás itt nem dönt kedvezményről. Kilépéskor a memóriában tartott adatok törlődnek.

## Mi futott le?

- **IMPLEMENTED** · A [fizetési modell](../../integration/cake/lib/ucsn_lab/payment.dart) egész atomokkal számol. A [Cake-illesztés](../../integration/cake/lib/ucsn_lab/cake_balance.dart) a [v6.6.1](https://github.com/cake-tech/cake_wallet/tree/aca188cc41874c86157f5bfa88364626188861b5) eredeti `Money` és `Balance` típusait használja. Az összeg nyolc tizedesjegyig adható meg. A tesztképernyő nem fér hozzá a felhasználó tárcájához.
- **VERIFIED helyben** · Flutter 3.41.9, Dart 3.11.5, Linux x64. [8 modellteszt](../../integration/cake/test/payment_test.dart) és [2 felületi teszt](../../integration/cake/test/lab_page_test.dart) sikeres, tiszta másolatból megismételve. A Flutter statikus elemzője nem jelzett hibát. A tesztek lefedik a 64 bites előjeles határt, a 180 milliárdos referenciaértéket, a díj kerekítését, a fedezethiányt, a tárcaváltást, a többszörös jóváhagyást és az eltérő sorrendű eseményeket. A felületi próba 360 × 740-es nézetben is megnyitotta a tesztet a menüelemről.
- **Forrásellenőrzés** · 14 forrásfájl azonosítóját összevetettük a Cake Git-fájával. A [helyi előkészítés](../../integration/cake/tool/prepare.py) SHA-256-tal ellenőrzi őket, és a teszthez 11 eredeti Dart-fájlt másol át a licenccel. A szűkített csomag az intl 0.20.2 és a collection 1.19.1 csomagtári kiadását használja. A teljes Cake Git-függőségei külön ellenőrzést igényelnek.
- **Nyitott** · A teljes Cake alkalmazás fordítása és a beillesztett menü futtatása hátravan. A [Linux build](https://github.com/cake-tech/cake_wallet/blob/aca188cc41874c86157f5bfa88364626188861b5/docs/builds/LINUX.md) Docker-környezete itt hiányzik. A közvetlen előkészítés után a Git TLS-tanúsítvány ellenőrzése megállította a `zkool2` letöltését. A tanúsítvány-ellenőrzést bekapcsolva hagytuk. Telepítő nem készült.

## Megismétlés tiszta munkakönyvtárból

Python 3.10+, Git és a fenti Flutter SDK szükséges. A parancsok a Wallet tároló gyökeréből indulnak. A letöltött függőségek helyi gyorsítótárával a `flutter pub get` parancsnál az `--offline` kapcsoló is használható.

```bash
cd integration/cake
git clone --branch v6.6.1 --depth 1 https://github.com/cake-tech/cake_wallet.git .cake/source
python3 tool/prepare.py .cake/source
flutter pub get --enforce-lockfile
flutter analyze --no-pub lib test
flutter test --no-pub -j 1 -r expanded
```

A következő opcionális lépés külön forrásmásolatot készít a Cake menüjének ellenőrzéséhez. A célmappa legyen új. Az előkészítő elutasítja a forrást, ha a 14 ellenőrzött fájl bármelyike eltér.

```bash
python3 tool/prepare.py .cake/source --stage .cake/debug-cake
```

A másolatban egyetlen meglévő fájl változik, a `lib/new-ui/pages/settings_page.dart`. Három új Dart-fájl kerül a `lib/ucsn_lab` könyvtárba. A teljes Cake előkészítése után a másolat gyökerében a `flutter run --debug --dart-define=UCSN_LAB=true` engedélyezi a Beállítások új elemét. Éles tárca, valódi kulcs és hálózati pénzmozgás nem része a próbának.

## A közös teszt feltételei

A [következő próbán](07_CAKE_INTEGRACIOS_SPRINT.md#coin) a tesztazonosítókat és a helyi eseményeket a hálózattól kapott, ellenőrizhető adatok váltják fel. Ehhez a [WQ07](06_KERDESEK.md#wq07) cím- és aláírási mintái, a [WQ06](06_KERDESEK.md#wq06) verziózott műveletei, az eszközön végzett aláírás és a [WQ10](06_KERDESEK.md#wq10) szerinti újracsatlakozás szükséges. A teszttárcák közötti váltás még nem jelent valódi tárcalétrehozást vagy kulcs-helyreállítást. A megosztott jutalék, a profil és a közösségi funkciók külön fejlesztési feladatok.
