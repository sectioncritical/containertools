# syntax=docker/dockerfile:1

ARG ALPINE_IMAGE=alpine:3.22

FROM ${ALPINE_IMAGE} AS build

# set up build tools

RUN apk add --no-cache \
    build-base \
    git \
    python3

WORKDIR /src

# get cppcheck source

ARG CPPCHECK_REPO=http://forgejo.local/developerole/cppcheck.git
ARG CPPCHECK_TAG=2.21.0

RUN git clone --depth 1 --branch ${CPPCHECK_TAG} ${CPPCHECK_REPO} cppcheck

# build cppcheck from source

WORKDIR /src

# option HAVE_RULES=yes ; requires pcre

RUN cd cppcheck \
    && make MATCHCOMPILER=yes FILESDIR=/usr/share/cppcheck \
       CXXFLAGS="-O2 -DNDEBUG -Wall -Wno-sign-compare -Wno-unused-function" install \
    && cd .. \
    && rm -rf cppcheck

# create the utility container

FROM ${ALPINE_IMAGE} AS final

LABEL org.opencontainers.image.source="https://github.com/sectioncritical/cppcheck"

RUN apk add --no-cache \
    libstdc++ \
    libgcc

RUN addgroup -g 1000 app && adduser -D -u 1000 -G app app

USER app

COPY --from=build /usr/bin/cppcheck /usr/bin/cppcheck
COPY --from=build /usr/bin/cppcheck-htmlreport /usr/bin/cppcheck-htmlreport
COPY --from=build /usr/share/cppcheck/ /usr/share/cppcheck/

WORKDIR /project
ENTRYPOINT ["cppcheck"]
