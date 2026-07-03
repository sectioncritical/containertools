# syntax=docker/dockerfile:1

ARG ALPINE_IMAGE=alpine:3.22

FROM ${ALPINE_IMAGE} AS final

LABEL org.opencontainers.image.source="https://github.com/sectioncritical/containertools"

RUN apk add --no-cache \
    mandoc \
    imagemagick \
    imagemagick-doc \
    imagemagick-heic \
    imagemagick-tiff \
    ffmpeg \
    ffmpeg-doc \
    pandoc \
    exiftool \
    mediainfo

RUN addgroup -g 1000 app \
    && adduser -D -u 1000 -G app app

USER app

WORKDIR /project
