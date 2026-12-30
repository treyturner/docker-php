# PHP-FPM

PHP 8.5.13 FPM, based on the official `php:8.5.13-fpm` image, with additional PHP extensions.

## Published tags

Both registries receive the same image:

```text
ghcr.io/treyturner/php:8.5.13-fpm
forgejo.treyturner.info/treyturner/php:8.5.13-fpm
```

## Inventory

In addition to the base image's extensions:

- `bcmath`, `bz2`, `calendar`, `exif`, `gettext`, `gmp`, `intl`, `ldap`
- `gd` with FreeType and JPEG support
- `mysqli`, `pdo_mysql`
- `pcntl`, `soap`, `sockets`, `tidy`, `xsl`, `zip`
- `imagick` 3.8.1

Development libraries added to build these extensions are removed after compilation;
their required runtime libraries are retained. Build tools inherited from the PHP
base image remain available.

## Builds

Pushes to `main` build and test the image before publishing to both registries.
Pull requests and manual runs build and test without publishing. Manual runs can
override `base-ref` and `imagick-version`.

The workflow resolves the Linux amd64 base to a digest on each run. It checks
the selected PHP and Imagick versions, loads every listed extension, encodes
and decodes a small PNG, and validates the PHP-FPM configuration. For manual
base overrides, use a compatible PHP-FPM image with a numeric PHP tag or an
accurate `PHP_VERSION` environment variable.

Only main pushes transfer a tested image to an isolated publisher. Both
version tags receive the same OCI index with one runnable amd64 image and
its build provenance. If a destination fails, rerun just the failed publish
job to reconcile the original shipment while retained. A newer main push
that runs this workflow supersedes older deliveries.
