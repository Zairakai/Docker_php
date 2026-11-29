<p align="center">
  <img src="assets/banner.png" width="720" alt="Zairakai PHP 8.4 Docker Image: lightweight, secure and optimized PHP images" />
</p>

# Zairakai PHP 8.4 Docker Image

[![Main][pipeline-main-badge]][pipeline-main-link]
[![Security][security-badge]][security]

[![License][license-badge]][license]
[![PHP][php-badge]][php]
[![Release][release-badge]][release]

[![Docker Pulls][docker-pulls-badge]][dockerhub]
[![Prod Image Size][docker-prod-size-badge]][dockerhub]
[![Dev Image Size][docker-dev-size-badge]][dockerhub]
[![Test Image Size][docker-test-size-badge]][dockerhub]

Lightweight, secure, and optimized PHP 8.4 FPM images designed for **Laravel** applications.

Production-ready PHP 8.4 FPM image with multi-stage builds for production, development, and testing.

## Features

### Production Stage (`prod`)

- PHP 8.4 FPM on Alpine Linux
- Essential extensions: Redis, Imagick, PDO MySQL/PostgreSQL, GD, Zip, Intl, mbstring, BCMath, OPcache, pcntl, sockets
- Composer 2
- OPcache optimized for production with JIT compilation
- Health check via PHP-FPM ping
- Non-root user (`www:www`)
- **Performance Monitoring**: Real-time metrics and health endpoints
- **Security Hardening**: Runtime security validation and vulnerability scanning
- **FPM Optimization**: Dynamic process manager tuning for system resources

### Development Stage (`dev`)

- All production features
- Xdebug for debugging and coverage
- Development tools: Git, jq, make, Vim, curl, wget, unzip, gnupg, ShellCheck, Node.js and `markdownlint-cli2`
- Database clients: MariaDB, PostgreSQL
- OPcache with validate_timestamps enabled
- Extended error reporting
- `phpdoc` - phpDocumentor, auto-generated API docs from source (docblocks + types)

### Test Stage (`test`)

- All production features
- PCOV for fast code coverage
- Git, jq and ShellCheck
- Node.js and `markdownlint-cli2` for the Markdown checks
- Testing environment optimized

## Quick Start

```bash
# Pull and run
docker run -d --name php-fpm -p 9000:9000 zairakai/php:prod

# Health check
curl http://localhost:9000/ping
# Response: pong

```

## Available Tags

| Version | Production | Development | Test |
| --- | --- | --- | --- |
| **Patch** | `zairakai/php:8.4.27` | `zairakai/php:8.4.27-dev` | `zairakai/php:8.4.27-test` |
| **Minor** | `zairakai/php:8.4` | `zairakai/php:8.4-dev` | `zairakai/php:8.4-test` |
| **Major** | `zairakai/php:8` | `zairakai/php:8-dev` | `zairakai/php:8-test` |
| **Latest** | `zairakai/php:latest` | `zairakai/php:latest-dev` | `zairakai/php:latest-test` |

The tag is the version of PHP the image contains (`8.4.27`). A new build of the same PHP version
gets a revision: `8.4.27-1`, `8.4.27-2`... Its Docker Hub tags (`8.4`, `8` and `latest`) move with it.

## Usage

<details>
<summary>Production</summary>

```yaml
# docker-compose.yml
services:
  php:
    image: zairakai/php:latest
    volumes:
      - ./:/var/www/html
    environment:
      - APP_ENV=production
```

</details>

<details>
<summary>Development</summary>

```yaml
services:
  php:
    image: zairakai/php:latest-dev
    volumes:
      - ./:/var/www/html
    environment:
      - APP_ENV=local
```

</details>

<details>
<summary>Testing</summary>

```yaml
services:
  php:
    image: zairakai/php:latest-test
    volumes:
      - ./:/var/www/html
    environment:
      - APP_ENV=testing
```

</details>

## Configuration

<details>
<summary>Custom PHP Settings</summary>

Mount your own `php.ini`:

```yaml
volumes:
  - ./custom-php.ini:/usr/local/etc/php/conf.d/custom.ini
```

</details>

<details>
<summary>Custom FPM Settings</summary>

Mount your own FPM config:

```yaml
volumes:
  - ./custom-fpm.conf:/usr/local/etc/php-fpm.d/zz-custom.conf
```

</details>

## Health Check

The image includes a health check that pings PHP-FPM:

```bash
docker inspect --format='{{.State.Health.Status}}' <container-id>
```

---

## Development

### Prerequisites

- Git
- Docker
- GNU Make (optional, for running tests)

<details>
<summary>Clone the Repository</summary>

This repository uses Git submodules for shared tooling. Clone with:

```bash
# Clone with submodules in one command
git clone --recurse-submodules https://gitlab.com/zairakai/dockers/php.git

# OR if already cloned without submodules
git clone https://gitlab.com/zairakai/dockers/php.git
cd php
git submodule update --init --recursive
```

</details>

<details>
<summary>Update Submodules</summary>

To update the `tooling` submodule to the latest version:

```bash
git submodule update --remote --merge
```

</details>

<details>
<summary>Build Images Locally</summary>

```bash
# Build production image
docker build --target prod -t zairakai/php:local .

# Build development image
docker build --target dev -t zairakai/php:local-dev .

# Build test image
docker build --target test -t zairakai/php:local-test .
```

</details>

<details>
<summary>Run Tests</summary>

```bash
# Run BATS tests (requires submodules)
make bats

# Or manually
bats tests/
```

</details>

<details>
<summary>CI/CD Pipeline</summary>

The project uses GitLab CI/CD with the following stages:

1. **Security** - Secret detection
2. **Validate** - Dockerfile linting (Hadolint), Markdown linting, Shellcheck
3. **Test** - BATS test suite
4. **Build** - Multi-stage Docker builds (prod/dev/test)
5. **Release** - Automated GitLab releases with changelog

</details>

---

## Security

- Non-root user (`www`, UID 1000)
- Production `php.ini` hardened: `disable_functions`, `open_basedir`, `expose_php = Off`, secure sessions
- OPcache with timestamp validation off in production
- Vulnerability scan of the `prod` and `dev` images in the pipeline

```bash
# Validate the security settings
make test-security
```

---

## Testing

```bash
make quality           # Markdownlint, ShellCheck and Hadolint
make bats              # All BATS tests (unit + integration)
make test-complete     # Quality, BATS and the three validation scripts
```

<details>
<summary>All test targets</summary>

| Command | Description |
| ------- | ----------- |
| `make quality` | Linting and validation |
| `make bats` | BATS test suite |
| `make bats-unit` | Unit tests only |
| `make bats-integration` | Integration tests only |
| `make test-config` | Configuration consistency |
| `make test-security` | Security settings |
| `make test-docker` | Docker structure |
| `make test-complete` | All of the above |

See [docs/TESTING.md](docs/TESTING.md) for the test structure and [docs/CONFIGURATION.md](docs/CONFIGURATION.md) for the configuration files.

</details>

---

## Quick Reference

```bash
make help              # All available commands
make quality           # Run all quality checks
make bats              # Run the BATS tests
make ci-full           # Quality checks and tests
make test-complete     # Complete validation
```

---

## Getting Help

[![License][license-badge]][license]
[![Security Policy][security-badge]][security]
[![Issues][issues-badge]][issues]

---

**Made with by [Zairakai][ecosystem]**

<!-- Reference Links -->
[pipeline-main-badge]: https://gitlab.com/zairakai/dockers/php/badges/main/pipeline.svg?ignore_skipped=true&key_text=Main
[pipeline-main-link]: https://gitlab.com/zairakai/dockers/php/-/commits/main
[license-badge]: https://img.shields.io/badge/license-MIT-blue.svg
[license]: ./LICENSE
[php-badge]: https://img.shields.io/badge/php-8.4-blue.svg
[php]: https://www.php.net/
[release-badge]: https://img.shields.io/gitlab/v/release/zairakai%2Fdockers%2Fphp?logo=gitlab
[release]: https://gitlab.com/zairakai/dockers/php/-/releases
[issues-badge]: https://img.shields.io/gitlab/issues/open-raw/zairakai%2Fdockers%2Fphp?logo=gitlab&label=Issues
[issues]: https://gitlab.com/zairakai/dockers/php/-/issues
[security-badge]: https://img.shields.io/badge/security-scanned-green.svg
[security]: ./SECURITY.md
[docker-pulls-badge]: https://img.shields.io/docker/pulls/zairakai/php?logo=docker
[dockerhub]: https://hub.docker.com/r/zairakai/php
[docker-prod-size-badge]: https://img.shields.io/docker/image-size/zairakai/php/latest?logo=docker&label=prod
[docker-dev-size-badge]: https://img.shields.io/docker/image-size/zairakai/php/latest-dev?logo=docker&label=dev
[docker-test-size-badge]: https://img.shields.io/docker/image-size/zairakai/php/latest-test?logo=docker&label=test
[ecosystem]: https://gitlab.com/zairakai/dockers
