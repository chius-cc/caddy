# syntax=docker/dockerfile:1

ARG CADDY_VERSION=2.11.9

FROM --platform=$BUILDPLATFORM caddy:${CADDY_VERSION}-builder-alpine AS builder

ARG CADDY_VERSION
ARG TARGETOS
ARG TARGETARCH

WORKDIR /build
COPY plugins.txt /build/plugins.txt

RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    set -eux; \
    ARGS=""; \
    while IFS= read -r line; do \
      line="${line%%#*}"; \
      line="$(printf '%s' "$line" | tr -d '[:space:]')"; \
      [ -z "$line" ] && continue; \
      ARGS="$ARGS --with $line"; \
    done < /build/plugins.txt; \
    CGO_ENABLED=0 GOOS="$TARGETOS" GOARCH="$TARGETARCH" \
      xcaddy build "v${CADDY_VERSION}" --output /usr/bin/caddy $ARGS

FROM caddy:${CADDY_VERSION}-alpine

COPY --from=builder /usr/bin/caddy /usr/bin/caddy
