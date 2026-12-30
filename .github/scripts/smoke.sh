#!/usr/bin/env bash
set -euo pipefail
image=${1:?}
platform=${2:?}
tag=${3:?}
run=(docker run --rm --network none --platform "$platform")

"${run[@]}" "$image" php -r '
  $required = [
    "bcmath", "bz2", "calendar", "exif", "gd", "gettext", "gmp",
    "intl", "ldap", "mysqli", "pcntl", "pdo_mysql", "soap",
    "sockets", "tidy", "xsl", "zip", "imagick",
  ];
  $missing = array_filter($required, fn($extension) => !extension_loaded($extension));
  if ($missing) {
    throw new RuntimeException("Missing extensions: " . implode(", ", $missing));
  }

  if (preg_match("/^([0-9]+(?:\\.[0-9]+){0,2})(?:-|$)/", $argv[1], $match)) {
    $wanted = $match[1];
    if (PHP_VERSION !== $wanted && !str_starts_with(PHP_VERSION, "$wanted.")) {
      throw new RuntimeException("Unexpected PHP version " . PHP_VERSION);
    }
  } elseif (!getenv("PHP_VERSION") || PHP_VERSION !== getenv("PHP_VERSION")) {
    throw new RuntimeException("PHP runtime does not match the base image version");
  }
  if (phpversion("imagick") !== $argv[2]) {
    throw new RuntimeException("Unexpected Imagick version " . phpversion("imagick"));
  }
  echo "PHP ", PHP_VERSION, " and Imagick ", phpversion("imagick"), ", all extensions loaded\n";

  $original = new Imagick();
  $original->newImage(3, 2, "red", "png");
  $decoded = new Imagick();
  $decoded->readImageBlob($original->getImageBlob());
  $pixel = $decoded->getImagePixelColor(1, 1)->getColor();
  if ($decoded->getImageFormat() !== "PNG" || $decoded->getImageWidth() !== 3 ||
      $decoded->getImageHeight() !== 2 || [$pixel["r"], $pixel["g"], $pixel["b"]] !== [255, 0, 0]) {
    throw new RuntimeException("PNG round trip failed");
  }
  echo "Imagick PNG round trip passed\n";
' -- "$tag" "${IMAGICK_VERSION:?}"
"${run[@]}" "$image" php-fpm -t
