# Testing Documentation

This document explains the testing strategy and how to run tests for this Docker image project.

## Test Structure

The tests are BATS suites, run with `make bats` (or `bats tests/`):

- **Unit tests** (`tests/unit/`) - the scripts and the shared tools
  - `01-docker-scripts.bats`: `healthcheck.sh` and the way the Dockerfile uses it
  - `02-tools-config.bats`: the `config.sh` helpers (colors, log functions, error counters)
- **Integration tests** (`tests/integration/`) - the Dockerfile, the Makefile and the configuration files
  - `10-docker-build.bats`: the Dockerfile and its health check
  - `11-makefile-targets.bats`: the `make` targets
  - `20-configuration.bats`: the PHP, FPM, OPcache, Xdebug and PCOV files
  - `21-docker-targets.bats`: the `prod`, `dev` and `test` targets of the Dockerfile
- **Helpers** (`tests/helpers/common.bash`) - shared setup and assertions

The validation scripts of `scripts/` (`validate-config.sh`, `validate-security.sh`, `validate-docker.sh`, `test-all.sh`) back the `make test-*` targets below.

## Running Tests

<details>
<summary>BATS tests</summary>

```bash
# Run all BATS tests
make bats

# Run one category
make bats-unit
make bats-integration

# Or one file or folder directly
bats tests/unit/
bats tests/integration/20-configuration.bats
```

</details>

<details>
<summary>Project validation</summary>

```bash
# Linting: Markdown, ShellCheck and Hadolint
make quality

# Quality checks and the BATS tests together
make ci-full

# Each validation script on its own
make test-config      # configuration consistency
make test-security    # security settings
make test-docker      # Docker structure

# All of the above
make test-complete
```

`make help` lists every target.

</details>

## Test Categories Explained

<details>
<summary>Configuration Tests (`tests/integration/20-configuration.bats`)</summary>

Validates:

- All configuration files exist and have correct syntax
- Production security settings are properly configured
- Production session security is enabled
- Production FPM and OPcache settings are optimized
- Development settings allow debugging (Xdebug, error display)
- The test configuration enables PCOV

</details>

<details>
<summary>Docker Structure Tests (`tests/integration/21-docker-targets.bats`)</summary>

Validates:

- All three Docker targets (prod/dev/test) exist
- Each target copies appropriate configuration files
- `dev` and `test` install `jq`, `prod` does not
- Non-root user configuration is correct
- Required directories are created
- Health check, port, working directory and labels are correct

</details>

<details>
<summary>Dockerfile and Makefile Tests (`tests/integration/10-*.bats`, `11-*.bats`)</summary>

Validates:

- The Dockerfile exists, copies `healthcheck.sh` and sets execute permissions
- The `HEALTHCHECK` instruction uses `healthcheck.sh`
- `make help`, `quality`, `bats`, `shellcheck` and `markdownlint` exist

</details>

<details>
<summary>Script Tests (`tests/unit/`)</summary>

Validates:

- Scripts exist and are executable
- Scripts use a valid shebang and strict error handling
- `config.sh` can be sourced and defines its helpers

</details>

## Testing Workflow

<details>
<summary>Before Commit</summary>

```bash
make quality
make bats
```

</details>

<details>
<summary>After Major Changes</summary>

```bash
# Quality checks, BATS tests and the three validation scripts
make test-complete
```

</details>

<details>
<summary>Before Tagging a Release</summary>

The tag pipeline builds the three targets, scans them and promotes them. To check the build locally first:

```bash
docker build --target prod -t zairakai/php:local .
docker build --target dev -t zairakai/php:local-dev .
docker build --target test -t zairakai/php:local-test .
```

</details>

## Test Troubleshooting

<details>
<summary>BATS Test Failures</summary>

1. **Permission Issues**: Ensure scripts are executable

   ```bash
   chmod +x scripts/*.sh
   ```

2. **Missing Dependencies**: Install the BATS framework

   ```bash
   make install-bats
   ```

3. **Helper Issues**: Check `tests/helpers/common.bash` exists

</details>

<details>
<summary>Configuration Test Failures</summary>

1. **Missing Files**: Check the configuration files exist

   ```bash
   ls -la config/prod/
   ```

2. **Missing Settings**: Compare the file with the setting the test greps for

</details>

<details>
<summary>Docker Test Failures</summary>

1. **Build Issues**: Check the Dockerfile syntax and the files it references
2. **User or Permission Issues**: Check the `USER` lines and the ownership in the Dockerfile

</details>

## Test Coverage

<details>
<summary>What's Tested</summary>

- **Configuration**: PHP, FPM, OPcache, Xdebug and PCOV settings
- **Security**: production hardening and session security
- **Docker Structure**: multi-stage build correctness
- **Script Quality**: shebang, error handling, ShellCheck

</details>

<details>
<summary>What's Not Tested (By Design)</summary>

- **Application Logic**: This is an image project, not an application
- **External Services**: No database/cache integration tests
- **Performance**: No load testing (out of scope)
- **Running Images**: The tests read the files; they do not start a container

</details>

## Continuous Integration

The GitLab CI pipeline has these stages: `security`, `validate`, `test`, `build`, `scan`, `promote` and `release`.

- **security**: secret detection
- **validate**: Dockerfile (Hadolint), versions, Markdown and ShellCheck
- **test**: `test:bats`, all BATS tests
- **build**: the three targets (`build:prod`, `build:dev`, `build:test`)
- **scan**, **promote**, **release**: vulnerability scan, publication and GitLab release

<details>
<summary>CI Test Commands</summary>

```bash
# What CI runs for the checks and the tests
make quality
make bats
```

</details>

## Adding New Tests

<details>
<summary>Adding BATS Tests</summary>

1. Create a new `.bats` file in `tests/unit/` or `tests/integration/`
2. Load the common helpers: `load "../helpers/common"`
3. Use descriptive test names
4. Follow existing test patterns

</details>

<details>
<summary>Adding Validation Scripts</summary>

1. Create the shell script in `scripts/`
2. Use `set -euo pipefail` for error handling
3. Add proper error messages and exit codes
4. Make it executable with `chmod +x`
5. Add a target to `tools/make/local.mk`

</details>

<details>
<summary>Example New Test</summary>

```bash
# tests/integration/22-new-feature.bats
#!/usr/bin/env bats

bats_require_minimum_version 1.5.0
load "../helpers/common"

@test "New feature is properly configured" {
  run grep -q "setting = value" "${PROJECT_ROOT}/config/prod/file.conf"
  [[ "$status" -eq 0 ]]
}
```

</details>
