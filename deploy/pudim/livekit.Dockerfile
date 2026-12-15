FROM golang:1.27.4-alpine3.24@sha256:70bd7ddea8b6cbe5d6943cde279d6b67feb10cc924fb9100d1d8757c1575b280 AS build
WORKDIR /src
ADD --checksum=sha256:be703c4c2c70b644039ffe4eec44e88fdb72eb6556c8dc5dc48120987873532d https://codeload.github.com/livekit/livekit/tar.gz/refs/tags/v1.14.0 livekit.tar.gz
RUN tar -xzf livekit.tar.gz --strip-components=1 && rm livekit.tar.gz
COPY deploy/pudim/livekit-turn-domain.patch /tmp/turn-domain.patch
RUN apk add --no-cache patch && patch -p1 < /tmp/turn-domain.patch
ENV GOTOOLCHAIN=local CGO_ENABLED=0
RUN go build -trimpath -buildvcs=false -o /out/livekit-server ./cmd/server

FROM scratch
COPY --from=build /out/livekit-server /livekit-server
COPY --from=build /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
USER 65532:65532
ENTRYPOINT ["/livekit-server"]
