#!/bin/bash
set -e

php_version="$(php -v | head -n 1 | awk '{print $2}')"
echo "zairakai/php:${IMAGE_VERSION} (PHP ${php_version}) [${GIT_COMMIT:0:7}]"

exec "$@"
