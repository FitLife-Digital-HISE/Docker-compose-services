# Postman API-tests

| Fil | Indhold |
|---|---|
| `collection.json` | Alle requests og tests (**FitLife-4.Eksamen**) |
| `environment.json` | URL'er til lokale containere (**FitLife-local-env**) |
| `environment.production.json` | URL'er til Azure via gatewayen (**FitLife-production-env**) |

Testene kan køres på to måder: lokalt eller mod produktion. Det eneste, der skifter, er environment-filen.

## Mulighed 1: Lokalt

**1. Start containerne** (fra mappen med alle repos):

```bash
cd Docker-compose-common && docker compose up -d
cd ../Docker-compose-services && docker compose up -d
```

**2. Importér i Postman**

1. Klik **Import** øverst til venstre.
2. Træk `collection.json` og `environment.json` ind, og klik **Import**.

**3. Vælg environment**

Vælg **FitLife-local-env** i dropdown'en øverst til højre for at få urlerne

**4. Kør testene**

1. Højreklik på **FitLife-4.Eksamen** → **Run collection**.
2. Behold rækkefølgen og klik **Run FitLife-4.Eksamen**.

**Fra terminalen i stedet** (som i CI):

```bash
npm install -g newman
newman run postman/collection.json --environment postman/environment.json
```

## Mulighed 2: Mod produktion (Azure)

Hvis løsningen er deployet

**1. Find den offentlige IP**

Den skifter, hver gang ressourcegruppen er slettet og deployet igen, så tjek den først:

```bash
az login
az network public-ip show --resource-group fitlife-prod --name fitlife-prod-frontend-pip --query ipAddress -o tsv
```

**2. Importér i Postman**

Som under mulighed 1, men træk `collection.json` og `environment.production.json` ind.

**3. Vælg environment og sæt IP'en ind**

1. Vælg **FitLife-production-env** i dropdown'en øverst til højre.
2. Klik på **Environments** i venstre side og åbn **FitLife-production-env**.
3. Sæt `PublicIp` til `http://` + IP'en, fx `http://20.91.12.34`, og gem med **Ctrl+S**.

Resten af URL'erne bygges ud fra `PublicIp`, så det er det eneste, der skal ændres.

**4. Kør testene**

Som under mulighed 1.

## Rækkefølge

Kør altid hele collectionen fra toppen, da requests bruger id'er og tokens fra de forrige:

**Post → Get → Update → Delete → Get To Confirm Delete → Scenarios**

Scenarierne opretter og sletter deres egne brugere, så de kan også køres hver for sig (højreklik på scenariet → **Run folder**).
