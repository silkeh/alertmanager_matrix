FROM --platform=$BUILDPLATFORM golang:alpine AS build
ARG TARGETOS
ARG TARGETARCH
ARG TARGETVARIANT
ARG BUILDPLATFORM
ENV GOPATH="/build/.go"
COPY [".", "/build"]

RUN cd /build && \
    GOARM=${TARGETVARIANT#v} GOOS=$TARGETOS GOARCH=$TARGETARCH CGO_ENABLED=0 go build -ldflags="-s -w" ./cmd/alertmanager_matrix

FROM scratch
COPY --from=build ["/etc/ssl/cert.pem", "/etc/ssl/certs/ca-certificates.crt"]
COPY --from=build ["/build/alertmanager_matrix", "/usr/local/bin/"]
ENTRYPOINT ["/usr/local/bin/alertmanager_matrix"]
