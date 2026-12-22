# Bolti QR fizetési próba · 2026. december 22.

[A kétgépes hálózat javításai, TLS és helyreállítás](2026-12-22-halozat.md#javitasok) · [Frissített időmérések](2026-12-22-recovery-tls.json)


[A futás JSON-jegyzőkönyve](2026-12-22.json) két külön teszthálózat eredményét tartalmazza. A fizetésazonosítókat egy eseten belül kell összevetni. A végleges nyugta mindkét esetben ugyanazt a fizetést azonosítja, mint a bolt jóváírása.

| Vizsgált forrás | Git SHA |
| --- | --- |
| Összevont Wallet a javítással | `6b324d8ecd427b1d49b0ac022fa5170d878a8555` |
| Wallet, bolti QR | `651e0f7195b79d23bd3bff35e5a2926bc2cf0f2f` |
| Wallet, adaptív fizetés | `1f969e4b852be4b1f6232d183a0b40c32a30200e` |
| [UCSN-Coin prototype](https://github.com/neero03gds-a11y/UCSN-Coin/commit/841bc6f863d05e21760c95f4684ae94d307d0dbb) | `841bc6f863d05e21760c95f4684ae94d307d0dbb` |

A két forráság az összevont Wallet előzménye. A jegyzőkönyv külön dokumentációs commitban került a tesztelt kód után.

## Mit látott a három tárca?

A bolt az AccountPanel felületén 0,01 UCSN összegű, aláírt kérelmet készített. Mindkét S05SendPanel ugyanazt a QR-tartalmat kapta a beolvasó visszahívásán át. A teszt a „Jóváhagyás, aláírás és küldés” gombbal indította az utalást. A felület végezte az aláírást, a mentést és a beadást. A teszt a Cake integráció tényleges Flutter-paneljeit futtatta. A teljes natív alkalmazás indítása és a telefonkamerás beolvasás kívül esett a próbán.

1. **Két jóváhagyás.** Kézi frissítés nélkül egyetlen fizető kapott végleges nyugtát. Az első tárca 5 000 000 atomjából 3 994 995 maradt. A terhelés a vételárból, 5 000 atom jutalékból és 5 atom üzemeltetési díjból állt. A második tárca 5 000 000 atomja megmaradt, és a foglaltságot jelző üzenetet látta. Az angol beállítással futó tesztben ennek szövege „This request has already been reserved.” A magyar változat „Ezt a kérelmet már lefoglalták.” A bolt egyetlen tételt kapott.
2. **Megszakított kapcsolat.** Az igazolt foglalás után a teszt a bolt tárcája és csomópontja közötti kapcsolatot, valamint a csomópont hálózati kapcsolatát is megszakította. A 3,627 másodperces kiesés alatt 1 000 000 atom függőben maradt, a végleges egyenleg 0 volt. A másik vevő ekkor már nem írhatta alá a foglalt kérelmet. A helyreállításkor a két futó szavazóhoz csatlakozott a harmadik szavazó és az olvasó csomópont. A teszt a mentett aláírt megbízást ismét beadta, és mezőnként azonos végleges nyugtát kapott. Mind a négy külön folyamat saját előzményeiben egyetlen jóváírás szerepelt. A végleges egyenleg mindegyiken 1 000 000 atom, a függő összeg 0 volt.

A fizetőnél a tartós bolti kérelem végleges nyugtájához a Wallet a saját megbízás azonosítóját és a hálózati igazolást is ellenőrzi. Az eltérő ellenőrzőponttal végzett próba elutasítást várt és kapott. A helyreállítás után a fizető a felületen kérhette le a nyugtát. Az ismételt beadást a teszt a tárcából visszaolvasott, már aláírt tranzakcióval végezte.

## Az eredmények ellenőrzése

A `same_qr` részben a `payer_payment` és a `shop_payment` egyezik, az `other_payment` különbözik. A `winner_index` nullától indul. A `disconnect` részben az `offline.held_payment`, a két fél azonosítója, a `replayed_receipt.payment` és mind a négy `nodes[].payment` megegyezik. A `credits` a bejövő előzményekből számolt tételszám. A négy csomópont ugyanannak a jóváírásnak négy másolatát tárolja.

A korábbi hálózati versenyteszt az első csomópont véglegesítése után a távoli csomóponton azonnal újra beadta a tranzakciót. Ez a másik csomópont felzárkózása előtt hibát okozhatott. A javított próba mindkét csomópont végleges igazolását megvárja, és a teljes nyugtákat összehasonlítja.

A tesztelt Wallet-verzión a Cake kulcskezelő és fizetési moduljának 18 tesztje kihagyás nélkül átment. A Flutter statikus elemzője nem jelzett hibát, és az újraindítási és helyreállítási próba is sikerült.

## Megismétlés

A fenti forrásverziók tiszta munkakönyvtárából, Flutter 3.41.9 és a Coin rendszerlabor követelményeit tartalmazó aktív Python-környezettel, a Wallet `integration/cake/keys` könyvtárában futtatható. A `COIN` változó a Coin checkout abszolút útvonala legyen. A jelentéshez új fájlnevet kell megadni.

```sh
flutter pub get --enforce-lockfile
flutter analyze --no-pub lib test tool
python3 -B tool/check_merchant.py "$COIN" /tmp/ucsn-merchant-run.json
flutter test --no-pub -j 1 -r expanded --dart-define=UCSN_COIN_ROOT="$COIN"
dart tool/check_restart.dart
```

A futtató ellenőrzi a két Git-verziót a célzott próba előtt és után. Az új tárcák, kérések és tranzakciók minden futásban új azonosítókat kapnak. A nyertes sorrendje változhat.

## Natív Cake · 2026. december 22.

[A natív jegyzőkönyv](2026-12-22-native.json) két új, külön hálózatú próbát tartalmaz. A készülékmodell iPhone 16e, az iOS-szimulátor verziója 27.2. A teljes Cake alkalmazás saját navigációjával nyitottuk meg a tárcát a Beállításokból. Minden szereplő külön alkalmazáspéldányt, új tesztkulcsot és külön szimulátort kapott. A Cake fogadófelületén megjelenített QR-kódot a teszt képernyőképről ZXinggel dekódolta, majd a szöveget a fizető címmezőjébe írta. A kamera és a kameraengedély kezelése külön fizikai készülékes ellenőrzést igényel. A jóváhagyást a vezérlő a „Jóváhagyás, aláírás és küldés” gomb tényleges megérintésével automatizálta.

| Eset | Fizető és bolt | Ellenőrzés |
|---|---|---|
| Két vásárló ugyanarra az egyszeri kérésre | A végleges nyugtát kapott, B a foglaltságot látta. A bolt egy jóváírást mutatott. | A fizetőknél 3 994 995 és 5 000 000 atom maradt. A bolt végleges egyenlege 1 000 000 atom. |
| Kapcsolat megszakítása az igazolt foglalás után | 3,639 másodpercig 1 000 000 atom függőben, 0 végleges. A tárca és a csomópont kapcsolata is megszakadt. | Helyreállás után ugyanaz a nyugta tért vissza az eltárolt aláírás újbóli beadására. Négy külön folyamat, mindegyiken egy jóváírás ugyanahhoz az azonosítóhoz. A függő összeg 0. |

A kapcsolatvesztéskor két szavazó működött. A harmadik szavazó és az olvasó a helyreállításkor csatlakozott. A versenytesztben két külön befogadóhoz és egy tanúhoz kapcsolódott a három alkalmazás. Az időtúllépéssel megszakadt korábbi indítások és az első képkimentési hiba a jóváhagyás előtt történtek. Az első képkimentéskor a simctl a megadott jelet fájlnévnek vette. A végleges teszt külön ideiglenes PNG-fájlba kéri a képet, az olvasás után ezt eltávolítja.

### Ismétlés az eredeti forráson

A Wallet `61d72c78b531cf9403beba63f1f02aa647309ffd` a korábbi méréshez képest csak a jegyzőkönyvvel bővült. A Coin `841bc6f863d05e21760c95f4684ae94d307d0dbb`, a Cake `aca188cc41874c86157f5bfa88364626188861b5`. A JSON a Dart-vezérlő és a futtatott kernel SHA-256 lenyomatát is rögzíti.

1. Az eredeti SHA-kon használj külön, tiszta Wallet- és Coin-példányt. A [natív vezérlőt](native.py) és a [Dart-tesztet](merchant_native_test.dart) ebből a dokumentációs változatból vedd át külön mappába.
2. A [teljes Cake-próba](../full_ui/run.py) stage lépésével készítsd elő a fenti Cake-revíziót. A generált források és az iOS-függőségek telepítése után a Dart-tesztet az `integration_test` mappába másold a `ws03_ui_test.dart` mellé. A használt Flutter 3.41.9, a Python képolvasó függőségei Pillow 13.0.0 és zxing-cpp 3.2.2. A Python-környezet tartalmazza a Coin rendszerlabor követelményeit is.
3. A Cake gyökerében az integrációs belépési ponttal fordíts. A vezérlő külön szimulátorkészletet használ. Az alábbi változók abszolút útvonalak, az OUT új fájlnév.

```sh
flutter build ios --simulator --debug --no-pub \
  --target=integration_test/merchant_native_test.dart \
  --dart-define=UCSN_LAB=true --dart-define=CI_BUILD=true
python3 -B "$DRIVER/native.py" --wallet "$WALLET" --coin "$COIN" \
  --upstream "$CAKE" --devices "$DEVICES" --output "$OUT"
```

A képernyőképek, a feloldási adatok, a kulcsok és az eszközök helyi azonosítói nem részei a jegyzőkönyvnek. Az ismétlések hálózat- és fizetésazonosítói változnak.

## Helyi teszthálózat, időmérés és helyreállás

A [2026. december 22-i hálózati értékelés](2026-12-22-halozat.md) tartalmazza a Mac és Windows kétirányú fizetését, a négy csomópont ellenőrzését, az üzenet- és tranzakcióidőket, az időtúllépéseket és a mért gyenge pontokat. A [működtetési leírás](network/README.md) és az [eredményeket összevető program](check_evidence.py) ugyanitt található.
