#!/bin/sh
# SPDX-License-Identifier: AGPL-3.0-or-later

VER="0.1"

# tool binaries provided by this container image
BINTOOLS="magick ffmpeg ffprobe pandoc exiftool mediainfo"
MANTOOLS="man-ffmpeg man-ffprobe man-magick"
# wrapper script to run this container image
TOOL_SCRIPT=mediatools-tool
# base name of the image
TOOLBASE=mediatools

# registry info
REGISTRY=ghcr.io
REGISTRY_USER=developerole
REGISTRY_TOKEN_NAME=ghcr-token
ORGANIZATION=sectioncritical

# i mage tags
BASE_TAG=${REGISTRY}/${ORGANIZATION}/${TOOLBASE}
DATE_TAG=$(date -Idate)

# wrapper script locations
DEPLOY_SCRIPT_PATH=~/.local/share/containertools
DEPLOY_BIN_PATH=~/.local/bin

usage()
{
    cat <<USAGE

Build, deploy, and manage container tool for [mediatools].

Usage:
  deploy.sh [options]

Options:
  -b, --build       Build the tool container image
  -p, --push        Push the image to registry
  -i, --install     Install local tool scripts
  -r, --remove      Remove local tool scripts
  -t, --test        Invokes each tool to verify deployed scripts
  -V, --version     Show script version
  -h, --help        Show help

The [frobtabs] container tool provides the following tools:
  * magick
  * ffmpeg
  * ffprobe
  * pandoc
  * exiftool
  * mediainfo

USAGE
}

about()
{
    cat <<ABOUT
deploy.sh version ${VER}
containertools deployment script
Copyright (C) 2026 Section Critical
License AGPLv3+: GNU AGPL version 3 or later <https://gnu.org/licenses/agpl.html>
This is free software: you are free to change and redistribute it.
There is NO WARRANTY, to the extent permitted by law.

ABOUT
}

build()
{
    podman build --layers -t ${BASE_TAG}:latest . || exit 1
    podman tag ${BASE_TAG}:latest ${BASE_TAG}:${DATE_TAG} || exit 1
}

push()
{
    echo "Checking registry login ..."
    podman login ${REGISTRY} --get-login
    if [ $? -eq 0 ]; then
        echo "Already logged in"
    else
        echo "Attempting to login to registry"
        podman login ${REGISTRY} --username ${REGISTRY_USER} --secret ${REGISTRY_TOKEN_NAME} || exit 1
    fi
    echo "Pushing images"
    podman push ${BASE_TAG}:latest
    podman push ${BASE_TAG}:${DATE_TAG}
}

install()
{
    mkdir -p ${DEPLOY_SCRIPT_PATH}
    cp ${TOOL_SCRIPT} ${DEPLOY_SCRIPT_PATH}/.
    chmod +x ${DEPLOY_SCRIPT_PATH}/${TOOL_SCRIPT}
    for bintool in ${BINTOOLS}; do
        echo "Installing launcher for $bintool"
        ln -s ${DEPLOY_SCRIPT_PATH}/${TOOL_SCRIPT} ${DEPLOY_BIN_PATH}/${bintool}
    done

    for mantool in ${MANTOOLS}; do
        echo "Adding man page $mantool"
        cp $mantool ${DEPLOY_BINPATH}/.
    done
}

remove()
{
    rm -f ${DEPLOY_SCRIPT_PATH}/${TOOL_SCRIPT}
    for bintool in ${BINTOOLS}; do
        rm -f ${DEPLOY_BIN_PATH}/${bintool}
    done
    for mantool in ${MANTOOLS}; do
        rm -f ${DEPLOY_BIN_PATH}/${mantool}
    done
}

testdeploy()
{
    local exitcode=0

    echo ""
    printf "Checking magick     ... "
    if magick --version >/dev/null 2>&1; then
        printf "OK\n"
    else
        printf "ERROR\n"
        exitcode=1
    fi

    printf "Checking ffmpeg     ... "
    if ffmpeg -version >/dev/null 2>&1; then
        printf "OK\n"
    else
        printf "ERROR\n"
        exitcode=1
    fi

    printf "Checking ffprobe     ... "
    if ffprobe -version >/dev/null 2>&1; then
        printf "OK\n"
    else
        printf "ERROR\n"
        exitcode=1
    fi

    printf "Checking pandoc     ... "
    if pandoc --version >/dev/null 2>&1; then
        printf "OK\n"
    else
        printf "ERROR\n"
        exitcode=1
    fi

    printf "Checking exiftool   ... "
    if exiftool -ver >/dev/null 2>&1; then
        printf "OK\n"
    else
        printf "ERROR\n"
        exitcode=1
    fi

    printf "Checking mediainfo  ... "
    if mediainfo --version >/dev/null 2>&1; then
        printf "OK\n"
    else
        printf "ERROR\n"
        exitcode=1
    fi

    exit $exitcode
}

if [ $# -eq 0 ]
then
    usage
    exit 0
fi

verbose=0

while [ $# -gt 0 ]; do
    case "$1" in
        -v|--verbose)
            verbose=1
            ;;

        -V|--version)
            about
            exit 0
            ;;

        -h|--help)
            usage
            exit 0
            ;;

        -b|--build)
            build
            exit 0
            ;;

        -p|--push)
            push
            exit 0
            ;;

        -i|--install)
            install
            exit 0
            ;;

        -r|--remove)
            remove
            exit 0
            ;;

        -t|--test)
            testdeploy
            exit 0
            ;;

        -*)
            echo "unknown option: $1" >&2
            exit 1
            ;;

        *)
            break
            ;;
    esac

    shift
done

