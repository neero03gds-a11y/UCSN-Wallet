# WS03 · Tartós próbatárcák

[Cake-felület és belső tesztcsomagok](12_CAKE_PROBACSOMAGOK.md)

2026-12-16 · [English](../en/11_PERSISTENT_TRIAL_WALLETS.md) · [Sprint](05_SPRINTEK.md#ws03) · [Címek és kulcsok](06_KERDESEK.md#wq07)

A letölthető WS03-tesztcsomagban a Cake első beállítása után a **Beállítások → UCSN • Tartós próbatárcák** menüpont nyitja meg a tárcatárat. A kiadott tesztcsomagban ezt az `UCSN_WS03_TRIAL` fordítási kapcsoló teszi elérhetővé. Az automatizált fejlesztői próbában az `UCSN_LAB` kapcsoló is megnyitja. Első megnyitáskor adj meg kétszer egy legalább 12 karakteres jelmondatot. További próbatárca hozzáadásakor az új lesz az aktív. A listából kiválasztott tárca helyi próbaüzenetet írhat alá. A tárcatár bezáráskor vagy az alkalmazás háttérbe kerülésekor zárolódik.

**Mentés és visszaállítás.** A „Titkosított mentés megjelenítése” az összes akkor meglévő próbatárcát és az aktív választást együtt menti. Másold ki a teljes szöveget. Új, üres alkalmazásprofilban válaszd a visszaállítást, illeszd be a mentést, majd add meg az eredeti jelmondatot. A később létrehozott tárcákhoz friss mentés kell. A jelmondat elvesztése esetén ez a változat nem tudja feloldani a mentést.

**Megvalósítás.** Minden tárca külön, véletlen 32 bájtos Ed25519 kulcsmagot kap. A nyilvános kulcsból képzett azonosító előtagja `ws03-local-`. A helyi tárcatár és az export azonos, verziózott titkosított adatot tartalmaz. A kulcsszármaztatás Argon2id (19 MiB, 2 menet, 1 szál, 16 bájt véletlen só), a titkosítás AES-256-GCM friss nonce-szal. A tárolási hely az alkalmazástámogatási könyvtárban `ucsn-ws03/vault.v1`. Mentéskor a kód zárolás alatt ellenőrzi az előző verziót, majd a kiírt ideiglenes fájlt átnevezi. Visszaállítás csak üres célba történik.

**Linuxon ellenőrizve.** A négy Flutter-teszt lefedi a képernyőről történő létrehozást, zárolást, feloldást és próbaaláírást, két külön tárca kezelését, az aktív választás mentését, az elavult módosítás és a sérült mentés elutasítását. Három külön Dart-folyamat létrehozta, újranyitotta, majd másik profilban helyreállította a tárcatárat. Mindkét azonosító, az aktív tárca és a rögzített kihívásra adott aláírás egyezett. A korábbi 20 fizetési teszt is sikerült. [Tesztek](../../integration/cake/keys/test) · [Újraindítási próba](../../integration/cake/keys/tool/check_restart.dart)

A helyi azonosító és a próbaaláírás WS03-fejlesztési formátum. A Coin által elfogadott cím és fizetési aláírás a [Q21](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q21) kérdéshez tartozik. A fizetési labor továbbra is nyilvános mintakulcsokat használ. A PIN, a biometria, az operációs rendszer kulcstára és az élő csomóponttal végzett próba nyitott.

## Próbatárca címének megosztása

A fejlesztői változatban oldd fel a tárcatárat, és válaszd ki a tárcát. A nyilvános cím melletti **Cím másolása** gombbal másolhatod a címet. Ha másik eszközre viszed át a címet, nyisd ki **A tárcacím QR-kódja** sort, és olvasd be a kódot a másik eszközzel. Mindkét mód ugyanazt a teljes, `ws03-local-` kezdetű címet adja. Az S05 teszthálózati utalásnál ezt illeszd a címzett mezőjébe. Aláírás előtt vesd össze a címzettet a kiválasztott tárca címével. Tárcaváltáskor az új tárca címét oszthatod meg. Zároláskor a QR-kód eltűnik.

## Windows és iOS közötti helyreállítás

2026-12-16 · A WS03 tárcakódjával fordított külön Flutter-próbaalkalmazásban ugyanaz a két, erre a futásra létrehozott tárca tette meg az oda-vissza utat. A mentés és a helyi tárcatár a Cake-be illesztett kódot használta. [GitHub-futás](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49713431901) · [Próbakód](../../integration/cake/keys/tool/transfer)

| Futtatási hely | Ellenőrzött eredmény |
|---|---|
| Windows x64 | Két külön aláírókulcs jött létre. A mentésben a második tárca volt aktív. |
| iPhone 16 Pro szimulátor | A Windows-mentés üres profilba visszaállt. Mindkét tárca a saját próbaüzenetére az eredeti aláírást adta. Az első tárcára váltás és újranyitás után új titkosított mentés készült. |
| Másik Windows-futtatógép | Az iOS-mentésből az első tárca nyílt meg aktívként. A két azonosító és mindkét aláírás egyezett az első Windows-futás eredményével. |

A teszt nyilvános próbajelmondatot használt. A fizikai iPhone-os ellenőrzés még nyitott.

## Mentés és visszaállítás a teljes Cake felületén

A teljes Cake Windows-felületén a forrásmentés elkészült. Mindkét próbatárcával sikerült az aláírás, és az újranyitás után a második maradt kiválasztva. [Windows-próba](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49725103337/job/153177623663)

A [felületi próba](../../integration/cake/checks/full_ui/ws03_ui_test.dart) elindítja a Cake főprogramját, majd egy erre az alkalomra létrehozott Solana-kulccsal végigmegy a Cake első beállításán. A főképernyőn megnyitja a Beállításokat, és az „UCSN • Tartós próbatárcák” menüpontot választja. A két UCSN-próbatárca mentése a képernyőn megjelenített titkosított szöveg. A fogadó gépen ez a szöveg kerül a visszaállító mezőbe.

A három szakasz egy futáson belül adja át a mentést. Az iPhone-szimulátoron az első tárcára váltunk. A visszaúton a Windows-próba ellenőrzi ezt a választást és mindkét azonosítót az eredeti Windows-eredményhez képest. Mindhárom szakaszban külön lefut a képernyőn a két próbaaláírás és a tárcatár bezárás utáni feloldása. Az [ellenőrzés](../../.github/workflows/ws03-cake-ui.yml) új futásonként új kulcsokat használ.

## Megismétlés

Az `integration/cake/keys` könyvtárban, Flutter 3.41.9 használatával:

```sh
flutter pub get --enforce-lockfile
flutter analyze --no-pub lib test tool
flutter test --no-pub -j 1
dart tool/check_restart.dart
```
