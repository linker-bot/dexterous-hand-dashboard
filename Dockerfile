# ---- Build Stage ----
FROM golang:1.27.5-alpine3.25@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS builder

WORKDIR /app

COPY --link go.mod go.sum ./
RUN go mod download

COPY --link . .

RUN CGO_ENABLED=0 GOOS=linux go build -ldflags="-s -w" -o dashboard-server .

# ---- Runtime Stage ----
FROM alpine:3.25.1@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e

WORKDIR /app

COPY --link static/ ./static/

COPY --link --from=builder /app/dashboard-server /app/dashboard-server

EXPOSE 9099

ENV SERVER_PORT="9099"

CMD ["/app/dashboard-server"]