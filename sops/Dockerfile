# syntax=docker/dockerfile:1

ARG ALPINE_IMAGE=alpine:3.24

FROM ${ALPINE_IMAGE}

LABEL org.opencontainers.image.title="sops"
LABEL org.opencontainers.image.description="SOPS/age utility container"
LABEL org.opencontainers.image.source="https://github.com/sectioncritical/containertools"
LABEL org.opencontainers.image.licenses="AGPLv3"

RUN apk add --no-cache \
    age \
    sops \
    vim

RUN addgroup -g 1000 app \
    && adduser -D -u 1000 -G app app

USER app

ENV EDITOR=vim
ENV SOPS_AGE_KEY_FILE=/keys/keys.txt

WORKDIR /project
