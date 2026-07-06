# syntax=docker/dockerfile:1

# using python 3.12 because of legacy simple-photo-gallery

FROM python:3.12.13-slim-trixie

LABEL org.opencontainers.image.title="mkdocs"
LABEL org.opencontainers.image.description="properdocs and website related utilities"
LABEL org.opencontainers.image.source="https://github.com/sectioncritical/containertools"
LABEL org.opencontainers.image.licenses="AGPLv3"

# try to minimize caches to reduce image size
ENV UV_NO_CACHE=1
ENV PIP_NO_CACHE_DIR=1
ENV NPM_CONFIG_CACHE=/tmp/npm-cache

# define virtual environment for python
ENV VIRTUAL_ENV=/opt/venv
ENV PATH="/opt/venv/bin:${PATH}"

# install necessary system packages
# clean as much as possible at the end
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    nodejs \
    npm \
    git \
    libxcb1 \
    libgl1 \
    libglib2.0-0 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && rm -rf /var/cache/apt/*

# install node utilities, clean when done
RUN npm install -g purgecss@8.0.0 \
    && npm cache clean --force \
    && rm -rf /tmp/npm-cache

# get uv
COPY --from=ghcr.io/astral-sh/uv:0.11.25 /uv /uvx /bin/

# create venv
RUN uv venv /opt/venv

COPY whl/kerogen-0.1.0-py3-none-any.whl /tmp/

# install all the python packages, clean when finished
RUN uv pip install \
    "setuptools<81" \
    pip-audit \
    properdocs==1.6.7 \
    properdocs-theme-mkdocs==1.6.7 \
    mkdocs-bootstrap==1.1.1 \
    mkdocs-bootswatch==1.1 \
    markdown-captions==2.1.2 \
    mkdocs-git-revision-date-localized-plugin==1.5.0 \
    linkchecker==10.6.0 \
    git+https://github.com/kroesche/simple-photo-gallery.git@localmain \
    /tmp/kerogen-0.1.0-py3-none-any.whl \
    && uv cache clean

# delete unneeded cache folders
RUN rm -rf /root/.cache /root/.npm /tmp/*

# create container user to avoid roor
# uses --create-home because linkchecker expects a home dir
RUN groupadd --gid 1000 app \
    && useradd --uid 1000 --gid app \
       --create-home --shell /usr/sbin/nologin app

USER app

WORKDIR /project
