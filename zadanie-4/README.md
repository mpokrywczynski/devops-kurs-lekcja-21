# Zadanie 4 – kompletny obraz produkcyjny

Obraz z witryną statyczną „Katalog usług”. Strona (`index.html`) jest generowana
**podczas budowania** skryptem `generuj.sh` z pliku `dane/uslugi.csv`.

## Pliki

| Plik | Po co |
|---|---|
| `Dockerfile` | dwa etapy: generowanie strony (Debian) → serwer Nginx bez roota |
| `.dockerignore` | nie wysyła do budowania zbędnych plików |
| `generuj.sh` | robi `index.html` z CSV |
| `dane/uslugi.csv` | dane strony |
| `nginx-serwis.conf` | port 8080 i `/zdrowie` dla healthchecka |
| `zbuduj.sh` | buduje obraz jednym poleceniem |

## Jak spełnia wymagania

| Wymaganie | Gdzie |
|---|---|
| multi-stage | `FROM ... AS generator` + drugi `FROM` (do obrazu trafia tylko HTML) |
| `.dockerignore` | plik `.dockerignore` |
| obraz bazowy przypięty do digestu | `FROM obraz:tag@sha256:...` w obu etapach |
| użytkownik nie-root | `USER 101` (użytkownik `nginx`), port 8080 |
| `HEALTHCHECK` | `wget` na `/zdrowie` co 30 s |
| etykiety OCI z wersją i rewizją Gita | `org.opencontainers.image.version` / `.revision` z `--build-arg` |
| `STOPSIGNAL` | `SIGQUIT` – Nginx kończy się łagodnie |
| forma exec | `CMD ["nginx", "-g", "daemon off;"]`, `HEALTHCHECK CMD [...]` |
| rozmiar < 60 MB | ok. 44 MB |
| zero HIGH/CRITICAL z poprawką | `apk upgrade` w ostatnim etapie |

## Uruchomienie

```bash
./zbuduj.sh 1.0.0
```

Rozmiar:

```bash
docker images katalog-uslug:1.0.0
```

Wynik: `43.6MB`.

Etykiety, użytkownik i sygnał:

```bash
docker image inspect katalog-uslug:1.0.0 \
  --format 'user={{.Config.User}} stop={{.Config.StopSignal}} ver={{index .Config.Labels "org.opencontainers.image.version"}} rev={{index .Config.Labels "org.opencontainers.image.revision"}}'
```

Wynik: `user=101 stop=SIGQUIT ver=1.0.0 rev=<skrót commita>`.

Skan Trivy:

```bash
trivy image --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 katalog-uslug:1.0.0
echo $?
```

Bez zainstalowanego Trivy to samo z kontenera:

```bash
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock aquasec/trivy:0.77.0 \
  image --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 katalog-uslug:1.0.0
echo $?
```

Wynik: `0` (0 podatności).

Uruchomienie i healthcheck (po ok. 30 s):

```bash
docker run -d --name katalog -p 8095:8080 katalog-uslug:1.0.0
curl -s http://localhost:8095 | grep -c "<tr>"
curl -s http://localhost:8095/zdrowie
docker inspect --format '{{.State.Health.Status}}' katalog
```

Wynik: `4` (nagłówek + 3 usługi), `ok`, `healthy`.

Czas zatrzymania:

```bash
time docker stop katalog
docker rm katalog
```

Wynik: ok. `0,9 s` (w WSL od 0,87 do 1,08 s). Sam Nginx kończy się po ok. 0,4–0,5 s od sygnału
(`State.FinishedAt` w `docker inspect`), reszta to narzut Dockera – nawet `docker kill`
trwał tu 1,5 s. Kod wyjścia `0` (a nie `137`) oznacza, że Nginx zakończył się sam po `SIGQUIT`,
a nie został zabity po 10 s.
