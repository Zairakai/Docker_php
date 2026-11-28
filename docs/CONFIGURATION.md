# Configuration Documentation

This document explains the PHP configuration structure used in this Docker image project.

## Configuration Structure

<details>
<summary>Production Environment (`config/prod/`)</summary>

- **`php.ini`** - Core PHP settings with security hardening
- **`fpm.conf`** - PHP-FPM process manager configuration
- **`opcache.ini`** - OPcache performance optimization settings

</details>

<details>
<summary>Development Environment (`config/dev/`)</summary>

- **`php.ini`** - Development-friendly PHP settings
- **`xdebug.ini`** - Xdebug debugging configuration

</details>

<details>
<summary>Test Environment (`config/test/`)</summary>

- **`php.ini`** - Test environment PHP settings
- **`pcov.ini`** - PCOV code coverage configuration

</details>

## Security Configuration

<details>
<summary>Production Security Features</summary>

```ini
; File access restrictions
allow_url_fopen = Off
allow_url_include = Off
open_basedir = /var/www/html:/tmp:/var/lib/php/sessions

; Function restrictions
disable_functions = exec,passthru,shell_exec,system,proc_open,popen

; Information hiding
expose_php = Off
```

</details>

<details>
<summary>Session Security</summary>

```ini
; Secure session settings
session.cookie_secure = On
session.cookie_httponly = On
session.cookie_samesite = Strict
session.use_strict_mode = On
```

</details>

<details>
<summary>User Security</summary>

- All containers run as non-root user `www` (UID 1000)
- Configuration files owned by `root:root`
- Application files owned by `www:www`

</details>

## Performance Configuration

<details>
<summary>OPcache Optimization</summary>

```ini
; Memory allocation
opcache.memory_consumption = 256
opcache.interned_strings_buffer = 16

; Performance settings
opcache.validate_timestamps = 0  ; Production only
opcache.max_accelerated_files = 20000

; JIT compilation
opcache.jit_buffer_size = 128M
opcache.jit = tracing
```

</details>

<details>
<summary>FPM Process Management</summary>

```ini
; Dynamic process manager
pm = dynamic
pm.max_children = 50
pm.start_servers = 10
pm.min_spare_servers = 5
pm.max_spare_servers = 15
pm.max_requests = 1000
```

</details>

## Development Configuration

<details>
<summary>Relaxed Security for Development</summary>

```ini
; Development-friendly settings
allow_url_fopen = On
display_errors = On
display_startup_errors = On
error_reporting = E_ALL
```

</details>

<details>
<summary>Xdebug Configuration</summary>

```ini
; Xdebug modes
xdebug.mode = develop,debug,coverage
xdebug.start_with_request = yes
xdebug.client_host = host.docker.internal
xdebug.client_port = 9003
```

</details>

## Test Configuration

<details>
<summary>Code Coverage</summary>

```ini
; PCOV settings
pcov.enabled = 1
pcov.directory = /var/www/html
pcov.exclude = "~vendor~"
```

</details>

## Environment Differences

| Setting | Production | Development | Test |
| ------- | ---------- | ----------- | ---- |
| `display_errors` | Off | On | On |
| `allow_url_fopen` | Off | On | not set |
| `expose_php` | Off | On | On |
| OPcache | Enabled, timestamps not validated | Enabled, timestamps validated | Disabled |
| Extensions | Core only | + Xdebug | + PCOV |

## Configuration Validation

The project includes validation scripts to ensure configuration consistency:

```bash
# Validate all configuration files
make test-config

# Validate security settings
make test-security

# Validate Docker structure
make test-docker

# Run complete validation
make test-complete
```

## Configuration Customization

<details>
<summary>Adding New PHP Extensions</summary>

1. Update `Dockerfile` base stage:

   ```dockerfile
   docker-php-ext-install -j"$(nproc)" new_extension
   ```

2. Add extension-specific configuration to appropriate environment files

</details>

<details>
<summary>Modifying Security Settings</summary>

1. Update `config/prod/php.ini` for security changes
2. Update `config/prod/fpm.conf` for FPM security
3. Run validation: `make test-security`

</details>

<details>
<summary>Performance Tuning</summary>

1. Adjust `config/prod/opcache.ini` for OPcache settings
2. Modify `config/prod/fpm.conf` for FPM tuning
3. Rebuild the image and run `make test-config`

</details>

## Troubleshooting

<details>
<summary>Configuration Issues</summary>

1. **Syntax Errors**: Run `make test-config` to validate
2. **Security Issues**: Run `make test-security` to audit
3. **Performance Issues**: Check OPcache and FPM settings

</details>

<details>
<summary>Extension Problems</summary>

1. Verify extension installation in Dockerfile
2. Check extension-specific configuration files
3. Validate with BATS tests

</details>

<details>
<summary>Docker Build Issues</summary>

1. Check configuration file existence: `make test-docker`
2. Verify file permissions in Dockerfile
3. Validate Docker structure with validation scripts

</details>
