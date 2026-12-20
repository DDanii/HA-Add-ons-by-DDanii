#############
ARG BUILD_ARCH
ARG BUILD_VERSION

FROM golang:1.23.4-alpine3.19 AS build

WORKDIR /app

COPY rootfs/ .

RUN go mod init launcher

RUN go mod tidy

RUN go mod download

ENV CGO_ENABLED=0 GOOS=linux GOARCH=$BUILD_ARCH

RUN go build -o launcher

FROM zimengxiong/pancakeslicer

COPY --from=build /app/launcher /launcher

USER 0:0

ENTRYPOINT ["/launcher"]

LABEL \
    io.hass.arch="${BUILD_ARCH}" \
    io.hass.type="addon" \
    io.hass.version=${BUILD_VERSION} \
    org.opencontainers.image.title="PancakeSlicer" \
    org.opencontainers.image.description="Self-hostable and Non-planar 3D Printer Slicer" \
    org.opencontainers.image.source="https://github.com/DDanii/HA-Add-ons-by-DDanii"