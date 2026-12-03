FROM golang:1.27-trixie AS build

WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -o /out/audio-gateway .

FROM debian:trixie-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates ffmpeg \
    && rm -rf /var/lib/apt/lists/* \
    && install -d -m 0700 -o 10001 -g 10001 /var/lib/audio-gateway/keys

COPY --from=build /out/audio-gateway /usr/local/bin/audio-gateway

USER 10001:10001
EXPOSE 8086
ENTRYPOINT ["/usr/local/bin/audio-gateway"]
CMD ["serve", "-config", "/etc/audio-gateway/config.yaml"]
