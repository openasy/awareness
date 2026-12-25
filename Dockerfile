# syntax=docker/dockerfile:1

FROM --platform=$BUILDPLATFORM ghcr.io/openasy/base-build:0.1.0 AS build
COPY . .
RUN --mount=type=cache,target=/root/.npm openasy-build

# Node runs the TypeScript sources directly; only production dependencies are copied. Awareness needs no extra binary:
# DNS TXT lookups and SMTP are Node's own, and it sends mail only through the admin's relay (ADR 0071). It needs no
# capability either.
FROM ghcr.io/openasy/base:0.1.0
COPY --from=build /out /
# Everything that is written goes to /data, so the root filesystem can be read-only (ADR 0022).
ENV AWARENESS_DB=/data/awareness.db
VOLUME /data
EXPOSE 8080
