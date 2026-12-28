# Wersja i rewizja Gita przychodzą z zbuduj.sh (--build-arg)
ARG VERSION=dev
ARG GIT_SHA=unknown

# --- Etap 1: generowanie strony ---
FROM debian:bookworm-slim@sha256:8fc23199a66929a35c183c2592c022cd5a99f07fd512fc0e1b9cee4b7329fe2c AS generator
WORKDIR /praca
COPY generuj.sh .
COPY dane/ ./dane/
RUN ./generuj.sh dane/uslugi.csv /wynik

# --- Etap 2: obraz wykonawczy ---
FROM nginxinc/nginx-unprivileged:1.31.7-alpine-slim@sha256:a8cb0f33d51fa107c96fd2bd3a71aaf564ec131e9d2bdf8700944f0ed8b170d7
# ARG sprzed pierwszego FROM trzeba powtórzyć w etapie, który go używa
ARG VERSION
ARG GIT_SHA
LABEL org.opencontainers.image.title="katalog-uslug" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.revision="${GIT_SHA}"

# Aktualizacja pakietów bazy (poprawki podatności), potem z powrotem bez roota
USER root
RUN apk upgrade --no-cache
USER 101

COPY --from=generator /wynik/ /usr/share/nginx/html/
COPY nginx-serwis.conf /etc/nginx/conf.d/default.conf

EXPOSE 8080
# Nginx po SIGQUIT kończy się łagodnie (dokańcza żądania)
STOPSIGNAL SIGQUIT
HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD ["wget", "-q", "--spider", "http://127.0.0.1:8080/zdrowie"]
CMD ["nginx", "-g", "daemon off;"]
