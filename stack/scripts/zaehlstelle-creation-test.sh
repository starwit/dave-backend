#!/bin/bash

BASE=http://localhost:8080

echo "Testen Anlegen Zaehlung. Szenario 1: Zaehlstelle existiert -> anfügen"
echo "Testen Anlegen Zaehlung. Szenario 2: Zaehlstelle existiert nicht -> erstellen,anfügen"

echo '1. Zaehlstelle anlegen bzw. finden (≤5 m → id der vorhandenen, sonst neue)'
ZS=$(curl -sS -H 'Content-Type: application/json' -X POST "$BASE/zaehlstelle/save" -d '{
  "stadtbezirkNummer": 1, "lat": 52.4199491, "lng": 10.7171103,
  "kommentar": "Zaehlstelle A", "sichtbarDatenportal": false
}' | jq -r .id); echo $ZS

echo '2. Gleiche Stelle ~2 m daneben → muss dieselbe id liefern (Szenario 1)'
curl -sS -H 'Content-Type: application/json' -X POST "$BASE/zaehlstelle/save" -d '{
  "stadtbezirkNummer": 1, "lat": 52.4199671, "lng": 10.7171253, "kommentar": "A erneut"
}' | jq -r .id

echo '3. ~750 m entfernt → neue id + generierte Nummer (Szenario 2)'
curl -sS -H 'Content-Type: application/json' -X POST "$BASE/zaehlstelle/save" -d '{
  "stadtbezirkNummer": 1, "lat": 52.4245, "lng": 10.725, "kommentar": "Zaehlstelle B"
}' | jq -r .id

echo '4. Zaehlung an eine Zaehlstelle haengen'
curl -sS -H 'Content-Type: application/json' -X POST "$BASE/zaehlung/save?zaehlstelle_id=$ZS" -d '{
  "datum": "2026-12-01", "zaehlart": "N", "lat": 52.4199491, "lng": 10.7171103,
  "projektNummer": "CRONIST-TEST-001", "projektName": "Cronist Test",
  "kreuzungsname": "Teststrasse / Beispielweg",
  "kategorien": ["KFZ","PKW","LKW","RAD","FUSS"], "zaehlIntervall": 15,
  "wetter": "NO_INFORMATION", "status": "CREATED", "quelle": "VIDEO",
  "zaehldauer": "DAUER_24_STUNDEN",
  "knotenarme": [{"nummer":1,"strassenname":"Teststrasse"},{"nummer":3,"strassenname":"Beispielweg"}],
  "fahrbeziehungen": [{"isKreuzung":true,"von":1,"nach":3},{"isKreuzung":true,"von":3,"nach":1}]
}'

echo '5. Pruefen'
curl -sS "$BASE/zaehlstelle/editZaehlstelle?id=$ZS" | jq '{id,nummer,lat,lng}'
curl -sS "$BASE/zaehlung/byProjektNummerPrefix?prefix=CRONIST-TEST" | jq