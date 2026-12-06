# Week 6 – Docker, SearXNG ja Nginx

## Docker ja SearXNG
SearXNG asennettiin Docker-konttiin.

Käytetty Docker-image:
- searxng/searxng:latest

Kontti käynnistyy automaattisesti palvelimen uudelleenkäynnistyksen jälkeen.

## Nginx Reverse Proxy
SearXNG on käytettävissä osoitteessa:

http://195.148.22.104/salainenhakukone/

## DNS ja HTTPS
DDNS-nimi:
https://srv092.dyn.oulu.net

HTTPS toteutettiin OAMK:n wildcard-sertifikaatilla.

## Virtuaalipalvelimet

HTTPS:
https://srv092.dyn.oulu.net

HTTP:
http://fip-195-148-22-104.kaj.poutavm.fi

Virtuaalipalvelimilla on omat dokumenttihakemistot.

## Testaus
- Docker ps
- Docker stats
- Nginx configuration test
- HTTP 200 OK
- HTTPS 200 OK

## Kuvakaappaus
docker-status.png sisältää Docker-kontin tilan ja resurssien käytön.
