#!/bin/sh
#
# Makes the files the OBS package python-lhafile is built from besides the source tarball, from
# the source distribution on PyPI (lhafile-<version>.tar.gz, python -m build --sdist), which OBS
# downloads itself.
#
# Usage: fsbuild/obs-files.sh <sdist> <output directory>
#
# The files, small, with names without the version, which .github/workflows/obs.yml puts in the
# GitHub release of the version:
#
# - python-lhafile.spec: its Source0 is the sdist's URL on PyPI.
# - python-lhafile.dsc, for OBS's debtransform, without a list of files: DEBTRANSFORM-TAR names the
#   sdist and DEBTRANSFORM-FILES-TAR the debian folder, and debtransform makes the Debian source
#   package from them when OBS builds.
# - debian.tar.xz: the debian folder of this repository (the sdist has none). The name matters:
#   OBS runs debtransform only when a source file's name starts with "debian.".
#
# The OBS package fetches the three files with its source services (download_url) and the sdist
# named in the spec (download_files). The versions in setup.py, the spec and debian/changelog must
# be the sdist's. Needs tar, xz and dpkg-dev.

set -e

if [ $# -ne 2 ]; then
    echo "Usage: $0 <sdist> <output directory>" >&2
    exit 2
fi
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SDIST_NAME="$(basename "$1")"
SDIST="$(cd "$(dirname "$1")" && pwd)/$SDIST_NAME"
mkdir -p "$2"
OUTPUT_DIR="$(cd "$2" && pwd)"

VERSION="${SDIST_NAME#lhafile-}"
VERSION="${VERSION%.tar.gz}"
SPEC_VERSION="$(sed -n 's/^%define version //p' "$PROJECT_DIR/python-lhafile.spec")"
DEBIAN_VERSION="$(sed -n '1s/^python-lhafile (\(.*\)-0) .*/\1/p' "$PROJECT_DIR/debian/changelog")"
if [ "$SPEC_VERSION" != "$VERSION" ] || [ "$DEBIAN_VERSION" != "$VERSION" ]; then
    echo "Error: $SDIST_NAME is $VERSION, but python-lhafile.spec has $SPEC_VERSION and" \
        "debian/changelog $DEBIAN_VERSION" >&2
    exit 1
fi

WORK_DIR="$(mktemp -d)"
trap 'rm -Rf "$WORK_DIR"' EXIT
cd "$WORK_DIR"
tar xzf "$SDIST"
cp -R "$PROJECT_DIR/debian" "lhafile-$VERSION/"

# dpkg-source writes the .dsc's fields from debian/ (without running debian/rules, so no build
# dependencies are needed); the files it lists are left out, since debtransform makes them.
ln -s "$SDIST" "python-lhafile_$VERSION.orig.tar.gz"
dpkg-source -b "lhafile-$VERSION" > /dev/null
awk '
    /^(Files|Checksums-[A-Za-z0-9]+):/ { skip = 1; next }
    skip && /^ / { next }
    { skip = 0; print }
    END {
        print "DEBTRANSFORM-TAR: " sdist
        print "DEBTRANSFORM-FILES-TAR: debian.tar.xz"
    }
' sdist="$SDIST_NAME" "python-lhafile_$VERSION-0.dsc" > "$OUTPUT_DIR/python-lhafile.dsc"

(cd "$PROJECT_DIR" && tar cfJ "$OUTPUT_DIR/debian.tar.xz" debian)
cp "$PROJECT_DIR/python-lhafile.spec" "$OUTPUT_DIR/python-lhafile.spec"
echo "Made python-lhafile.spec, python-lhafile.dsc and debian.tar.xz for" \
    "$SDIST_NAME in $OUTPUT_DIR"
