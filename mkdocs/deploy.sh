#!/bin/sh
# SPDX-License-Identifier: AGPL-3.0-or-later

VER="0.1"

# tool binaries provided by this container image
BINTOOLS="properdocs gallery-init gallery-build purgecss linkchecker kerogen"
# wrapper script to run this container image
TOOL_SCRIPT=mkdocs-tool
# base name of the image
TOOLBASE=mkdocs

# registry info
REGISTRY=ghcr.io
REGISTRY_USER=developerole
REGISTRY_TOKEN_NAME=ghcr-token
ORGANIZATION=sectioncritical

# image tags
BASE_TAG=${REGISTRY}/${ORGANIZATION}/${TOOLBASE}
DATE_TAG=$(date -Idate)
LOCAL_TAG="localhost/${TOOLBASE}"

# wrapper script locations
DEPLOY_SCRIPT_PATH=~/.local/share/containertools
DEPLOY_BIN_PATH=~/.local/bin

usage()
{
    cat <<USAGE

Build, deploy, and manage container tool for
[properdocs, purgecss, linkchecker, kerogen, simple-photo-gallery tools]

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

The [mkdocs] container tool provides the following tools:
  * properdocs
  * purgecss
  * gallery-init
  * gallery-build
  * linkchecker
  * kerogen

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
    podman tag ${BASE_TAG}:latest ${LOCAL_TAG}:latest || exit 1
    podman tag ${BASE_TAG}:latest ${LOCAL_TAG}:${DATE_TAG} || exit 1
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
        ln -s ${DEPLOY_SCRIPT_PATH}/${TOOL_SCRIPT} ${DEPLOY_BIN_PATH}/${bintool}
    done
}

remove()
{
    rm -f ${DEPLOY_SCRIPT_PATH}/${TOOL_SCRIPT}
    for bintool in ${BINTOOLS}; do
        rm -f ${DEPLOY_BIN_PATH}/${bintool}
    done
}

testdeploy()
{
    local exitcode=0

    echo ""
    printf "Checking properdocs     ... "
    if properdocs --version >/dev/null 2>&1; then
        printf "OK\n"
    else
        printf "ERROR\n"
        exitcode=1
    fi

    printf "Checking purgecss       ... "
    if purgecss --version >/dev/null 2>&1; then
        printf "OK\n"
    else
        printf "ERROR\n"
        exitcode=1
    fi

    printf "Checking linkchecker    ... "
    if linkchecker --version >/dev/null 2>&1; then
        printf "OK\n"
    else
        printf "ERROR\n"
        exitcode=1
    fi

    printf "Checking gallery-init   ... "
    if gallery-init --help >/dev/null 2>&1; then
        printf "OK\n"
    else
        printf "ERROR\n"
        exitcode=1
    fi

    printf "Checking gallery-build  ... "
    if gallery-build --help >/dev/null 2>&1; then
        printf "OK\n"
    else
        printf "ERROR\n"
        exitcode=1
    fi

    printf "Checking kerogen        ... "
    if kerogen --h >/dev/null 2>&1; then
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

