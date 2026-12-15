# Postman – sådan kommer du i gang

Mappen indeholder vores API-tests:

| Fil | Indhold |
|---|---|
| `collection.json` | Alle requests og tests (collection: **FitLife-4.Eksamen**) |
| `environment.json` | Variabler som URL'er til services (environment: **FitLife-local-env**) |

## 1. Start systemet

Testene kører mod de lokale containere, så de skal køre først:

```bash
cd Docker-compose-common
docker compose up -d

cd ../Docker-compose-services
docker compose up -d
```

## 2. Importér i Postman

1. Åbn Postman og vælg dit workspace.
2. Klik **Import** (øverst til venstre).
3. Træk begge filer ind: `collection.json` og `environment.json`.
4. Klik **Import**.

Nu ligger **FitLife-4.Eksamen** under *Collections* og **FitLife-local-env** under *Environments*.

## 3. Vælg environment

Vælg **FitLife-local-env** i dropdown'en øverst til højre. Uden den kender Postman ikke `{{BaseUrlUser}}` osv., og alle requests fejler.

Environment'et peger på services direkte (ikke gennem gatewayen):

| Variabel | Værdi |
|---|---|
| `BaseUrlUser` | `http://localhost:5002/api` |
| `BaseUrlAuth` | `http://localhost:5001/api` |
| `BaseUrlTraining` | `http://localhost:5004/api` |
| `BaseUrlClass` | `http://localhost:5003/api` |

Resten af variablerne (id'er, tokens, e-mails) udfyldes automatisk, mens testene kører.

## 4. Kør testene

Requests afhænger af hinanden (fx skal der være oprettet en bruger og logget ind, før der kan laves et personal training), så kør hele collectionen i rækkefølge:

1. Højreklik på **FitLife-4.Eksamen** → **Run collection**.
2. Behold rækkefølgen og klik **Run FitLife-4.Eksamen**.

Mapperne kører i denne rækkefølge:

| Mappe | Hvad den gør |
|---|---|
| Post | Opretter admin, member og coach, logger ind og opretter data |
| Get | Henter data |
| Update | Opdaterer data |
| Delete | Sletter data igen |
| Get To Confirm Delete | Tjekker at data er væk |
| Scenarios | Selvstændige forløb, fx at sletning af en bruger rydder op via RabbitMQ |

Hvert scenarie under *Scenarios* opretter og sletter sine egne brugere, så de kan også køres hver for sig (højreklik på scenariet → **Run folder**).

## Kør fra terminalen (som i CI)

```bash
npm install -g newman
newman run postman/collection.json --environment postman/environment.json
```
