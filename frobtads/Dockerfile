# syntax=docker/dockerfile:1

ARG ALPINE_IMAGE=alpine:3.22

FROM ${ALPINE_IMAGE} AS build

# set up build tools

RUN apk add --no-cache \
    build-base \
    cmake \
    git \
    pkgconf \
    curl-dev \
    ncurses-dev \
    curl

WORKDIR /src

# get frobtads source

ARG FROBTADS_REPO=https://github.com/realnc/frobtads.git
ARG FROBTADS_TAG=v2.0

RUN git clone --depth 1 --branch ${FROBTADS_TAG} ${FROBTADS_REPO} frobtads

# build frobtads from source

WORKDIR /src/frobtads
RUN mkdir build \
    && cd build \
    && cmake .. \
    && cmake --build . --target install

# get the adv3lite library

WORKDIR /src
RUN curl -L -o adv3lite-v.2.2.2.tar.gz https://github.com/EricEve/adv3lite/archive/refs/tags/v.2.2.2.tar.gz
RUN tar -xvf adv3lite-v.2.2.2.tar.gz

# create the frobtads image

FROM ${ALPINE_IMAGE} AS final

LABEL org.opencontainers.image.source="https://github.com/sectioncritical/containertools"

RUN apk add --no-cache \
    libcurl \
    ncurses-libs \
    libstdc++ \
    libgcc \
    frotz

RUN addgroup -g 1000 app \
    && adduser -D -u 1000 -G app app

USER app

COPY --from=build /usr/local/bin/t3make /usr/local/bin/t3make
COPY --from=build /usr/local/bin/frob /usr/local/bin/frob
COPY --from=build /usr/local/share/frobtads/ /usr/local/share/frobtads/
COPY --from=build /src/adv3lite-v.2.2.2/ /usr/local/share/frobtads/tads3/lib/adv3lite

WORKDIR /project
