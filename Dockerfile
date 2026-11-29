# BUILD ARGUMENTS - VERSIONS
# ================
# Minor line of the base image: the patch follows upstream, the tag of the release says which one
ARG PHP_VERSION=8.4

# PECL extensions
ARG IMAGICK_VERSION=3.8.1
ARG REDIS_VERSION=6.3.0
ARG XDEBUG_VERSION=3.5.3
ARG PCOV_VERSION=1.0.12

# Dev tooling
ARG PHPDOCUMENTOR_VERSION=3.10.0

# Build metadata
ARG IMAGE_VERSION=unknown
ARG GIT_COMMIT=unknown
ARG BUILD_DATE=unknown

# STAGE 0: BASE
# ================
FROM php:${PHP_VERSION}-fpm-alpine AS base

LABEL maintainer="Stanislas Poisson <stanislas.p@the-white-rabbits.fr>" \
  org.opencontainers.image.source="https://gitlab.com/zairakai/dockers/php" \
  org.opencontainers.image.licenses="MIT" \
  org.opencontainers.image.description="PHP 8.4 FPM Alpine base image"

ARG IMAGICK_VERSION
ARG REDIS_VERSION
ARG IMAGE_VERSION
ARG GIT_COMMIT
ARG BUILD_DATE

# Inject metadata as environment variables
ENV BUILD_STAGE=base \
  IMAGE_VERSION=${IMAGE_VERSION} \
  GIT_COMMIT=${GIT_COMMIT} \
  BUILD_DATE=${BUILD_DATE} \
  REDIS_VERSION=${REDIS_VERSION}

EXPOSE 9000

RUN addgroup -g 1000 www \
  && adduser -u 1000 -G www -s /bin/sh -D www \
  && install -d -m 0755 -o www -g www \
  /var/lib/php/sessions \
  /var/log/php \
  /tmp/opcache \
  /var/run/php \
  /var/www/html

WORKDIR /var/www/html

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

COPY --chown=root:root scripts/entrypoint.sh /usr/local/bin/entrypoint.sh
COPY --chown=root:root scripts/healthcheck.sh /usr/local/bin/healthcheck.sh

RUN chmod +x /usr/local/bin/*.sh

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD ["/usr/local/bin/healthcheck.sh"]

# Install system dependencies and PHP extensions
RUN apk add --no-cache \
  bash=5.3.9-r1 \
  fcgi=2.4.6-r0 \
  freetype=2.14.3-r0 \
  imagemagick=7.1.2.35-r0 \
  libjpeg-turbo=3.1.3-r0 \
  libpng=1.6.59-r0 \
  libzip=1.11.4-r2 \
  icu=78.1-r0 \
  oniguruma=6.9.10-r0 \
  libpq=18.7-r0 \
  && apk add --no-cache --virtual .build-deps \
  freetype-dev=2.14.3-r0 \
  imagemagick-dev=7.1.2.35-r0 \
  libjpeg-turbo-dev=3.1.3-r0 \
  libpng-dev=1.6.59-r0 \
  libzip-dev=1.11.4-r2 \
  icu-dev=78.1-r0 \
  oniguruma-dev=6.9.10-r0 \
  postgresql18-dev=18.7-r0 \
  linux-headers=7.0.0-r1 \
  $PHPIZE_DEPS \
  && docker-php-ext-configure gd --with-freetype --with-jpeg \
  && docker-php-ext-install -j"$(nproc)" \
  gd \
  zip \
  intl \
  mbstring \
  pdo_mysql \
  pdo_pgsql \
  bcmath \
  opcache \
  pcntl \
  sockets \
  && pecl install imagick-${IMAGICK_VERSION} \
  && docker-php-ext-enable imagick \
  && pecl install redis-${REDIS_VERSION} \
  && docker-php-ext-enable redis \
  && apk del .build-deps \
  && rm -rf /tmp/pear /var/cache/apk/*

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["php-fpm"]

# STAGE 1: PRODUCTION
# ================
FROM base AS prod

LABEL stage="prod" \
  description="Production-ready PHP 8.4 FPM"

ENV BUILD_STAGE=prod

COPY --chown=root:root config/prod/php.ini /usr/local/etc/php/conf.d/custom.ini
COPY --chown=root:root config/prod/fpm.conf /usr/local/etc/php-fpm.d/zz-custom.conf
COPY --chown=root:root config/prod/opcache.ini /usr/local/etc/php/conf.d/opcache.ini

USER www

# STAGE 2: DEVELOPMENT
# ================
FROM base AS dev

LABEL stage="dev" \
  description="Development PHP 8.4 with Xdebug"

ARG XDEBUG_VERSION
ARG PHPDOCUMENTOR_VERSION

ENV BUILD_STAGE=dev \
  XDEBUG_VERSION=${XDEBUG_VERSION} \
  PHPDOCUMENTOR_VERSION=${PHPDOCUMENTOR_VERSION} \
  COMPOSER_MEMORY_LIMIT=-1

USER root

RUN install -d -m 0755 -o www -g www /var/log/xdebug

COPY --chown=root:root config/dev/php.ini /usr/local/etc/php/conf.d/custom-dev.ini
COPY --chown=root:root config/dev/xdebug.ini /usr/local/etc/php/conf.d/xdebug.ini

# Install dev tools and Xdebug
RUN apk add --no-cache \
  git=2.54.1-r0 \
  jq=1.8.2-r0 \
  make=4.4.1-r4 \
  vim=9.2.1352-r0 \
  curl=8.23.0-r0 \
  wget=1.25.0-r3 \
  unzip=6.0-r16 \
  gnupg=2.4.9-r1 \
  shellcheck=0.11.0-r1 \
  nodejs=24.22.3-r0 \
  npm=11.12.1-r0 \
  mariadb-client=11.8.10-r0 \
  postgresql18-client=18.7-r0 \
  && apk add --no-cache --virtual .xdebug-build-deps \
  linux-headers=7.0.0-r1 \
  $PHPIZE_DEPS \
  && pecl install xdebug-${XDEBUG_VERSION} \
  && docker-php-ext-enable xdebug \
  && apk del .xdebug-build-deps \
  && rm -rf /tmp/pear /var/cache/apk/*

# Install markdownlint-cli2, which make markdownlint runs (Node comes from apk).
# Like the node image, it is installed unpinned: the latest release at build.
RUN npm install -g markdownlint-cli2 \
  && npm cache clean --force

# Install phpDocumentor - auto-generated API docs from source (docblocks +
# types), dev-only. Never baked into prod/test - see zairakai/laravel-twitch
# for a consumer example (`make docs`).
RUN curl -sL "https://github.com/phpDocumentor/phpDocumentor/releases/download/v${PHPDOCUMENTOR_VERSION}/phpDocumentor.phar" \
  -o /usr/local/bin/phpDocumentor.phar \
  && chmod +x /usr/local/bin/phpDocumentor.phar \
  && printf '#!/bin/sh\nexec php /usr/local/bin/phpDocumentor.phar "$@"\n' > /usr/local/bin/phpdoc \
  && chmod +x /usr/local/bin/phpdoc \
  && phpdoc --version

USER www

# STAGE 3: TEST
# ================
FROM base AS test

LABEL stage="test" \
  description="Test PHP 8.4 with PCOV for coverage"

ARG PCOV_VERSION

ENV BUILD_STAGE=test \
  PCOV_VERSION=${PCOV_VERSION} \
  PCOV_ENABLED=1 \
  COMPOSER_MEMORY_LIMIT=-1

USER root

RUN install -d -m 0755 -o www -g www \
  /tmp/coverage \
  /tmp/test-results

COPY --chown=root:root config/test/php.ini /usr/local/etc/php/conf.d/custom-test.ini
COPY --chown=root:root config/test/pcov.ini /usr/local/etc/php/conf.d/pcov.ini

# Install PCOV and the tools of the tests (Node is for markdownlint-cli2)
RUN apk add --no-cache \
  git=2.54.1-r0 \
  jq=1.8.2-r0 \
  shellcheck=0.11.0-r1 \
  nodejs=24.22.3-r0 \
  npm=11.12.1-r0 \
  && apk add --no-cache --virtual .pcov-build-deps \
  $PHPIZE_DEPS \
  linux-headers=7.0.0-r1 \
  && pecl install pcov-${PCOV_VERSION} \
  && docker-php-ext-enable pcov \
  && apk del .pcov-build-deps \
  && rm -rf /tmp/pear /var/cache/apk/*

# Install markdownlint-cli2, which make markdownlint runs
RUN npm install -g markdownlint-cli2 \
  && npm cache clean --force

USER www
