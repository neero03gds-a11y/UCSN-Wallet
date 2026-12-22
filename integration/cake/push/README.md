# iPhone · foglalási rendszerértesítés

Az iPhone UCSN próbatárcájához egy folyamatosan futó, saját értesítési közvetítő szükséges. A közvetítő a megadott v2 node aláírt válaszát és a foglalási bizonyítékot ellenőrzi, és az Apple Push Notification service-en át szöveges értesítést küld. A telefonon a zárolt képernyőn megjelenő szöveg egy UCSN-utalásról tájékoztat. Az összeg és a címek kimaradnak belőle. A Cake feloldása után a tárca a node-tól olvassa a végleges nyugtát és az egyenleget.

1. Az iOS próbaalkalmazáshoz saját bundle ID, Push Notifications jogosultsággal rendelkező fejlesztői profil és ehhez a témához érvényes APNs szolgáltatói tanúsítvány szükséges. A fejlesztői változat a sandboxhoz van beállítva. Kiadáskor a provisioning profil, a beágyazott aps-environment és a szolgáltatói környezet egyezzen.
2. A feloldott tárcában nyisd meg az **Egyenleg és előzmények** nézetet. Add meg a mindkét gépről elérhető node kapcsolati profilját, és frissíts. Válaszd a **Rendszerértesítés** gombot, engedélyezd az értesítéseket, és a privát regisztrációs fájlt vidd a saját közvetítőd gépére. A fájl a készülék értesítési tokenjét és a nyilvános tárcacímet kapcsolja össze. Kezeld privát adatként. Token-, tárca-, profil- vagy készülékváltáskor exportálj új regisztrációt, és állítsd le az előző figyelést.
3. A közvetítő gépén telepítsd az UCSN-Coin v2 Python-függőségeit és HTTP/2-t támogató curl-t. A PEM legyen az adott bundle ID-hoz jogosult szolgáltatói tanúsítvány és a hozzá tartozó titkos kulcs. Tartsd a fájlokat a saját felhasználói könyvtáradban, korlátozott hozzáféréssel.

```sh
python3 integration/cake/push/relay.py --coin /path/to/UCSN-Coin \
  --registration /private/registration.json --cert /private/provider.pem \
  --state /private/ucsn-alerts.sqlite
```

A regisztráció a tárcában látott utolsó végleges magasságtól indul. A SQLite-fájlt őrizd meg újraindítások között. Ha a közvetítő már a véglegesítés után indul, jóváírási jelzést küld. A sikeres foglalási jelzést követő véglegesítés önmagában nem generál újabb push-t. APNs elfogadás és a helyi állapot elmentése közti folyamatleálláskor a közvetítő újrapróbálhatja a küldést, ugyanazzal az összevonási azonosítóval. A push kézbesítése a készülék beállításaitól és az Apple szolgáltatásától is függ. A tárca minden esetben a végleges főkönyvből olvas. A figyelés leállításához állítsd le a közvetítőt és töröld a privát regisztrációját. A készüléken az iOS beállításaiban letilthatók a jelzések.

## Tests

`checks/closed_alert/trial.py` starts the actual v2 nodes and submits an actual signed payment while the recipient process is absent. In local mode the delivery function records the verified alert and a fresh Dart process reopens the encrypted test vault. In iOS Simulator mode the relay sends the actual generated payload through `simctl push` to the terminated Cake test bundle. On relaunch the instrumented build reads delivered notifications from iOS, opens the test vault and checks the rendered account panel. The simulator lane uses no Apple credentials. A physical phone and an APNs provider certificate are required to measure live Apple delivery.
