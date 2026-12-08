#!/bin/sh
# set-version.sh <vX.Y.Z> <YYYY-MM-DD>
# Release step: stamp the current k3sm release into the org profile. Run it in
# k3sm-io/.github after each k3sm release, then open and merge the PR. The
# SVGs are static (GitHub serves them through camo), so the version cannot be
# fetched live. It rewrites three places, all idempotent:
#   - spec.json                  the k3sm card footer
#   - card-k3sm-io-k3sm.svg      the same label, rendered
#   - ../../README.md            the "latest is vX.Y.Z, released DATE" line
# Then it validates the JSON and the SVG. Needs only sh and sed; the checks use python3 (or
# xmllint for the SVG alone) when present.
set -eu

[ $# -eq 2 ] || { echo "usage: $0 vX.Y.Z YYYY-MM-DD" >&2; exit 2; }
ver=$1
date=$2
case $ver in v[0-9]*.[0-9]*.[0-9]*) ;; *) echo "bad version '$ver' (want vX.Y.Z)" >&2; exit 2 ;; esac
case $ver in *[!0-9.v]*) echo "bad version '$ver' (want vX.Y.Z)" >&2; exit 2 ;; esac
case $date in [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) ;; *) echo "bad date '$date' (want YYYY-MM-DD)" >&2; exit 2 ;; esac

here=$(cd "$(dirname "$0")" && pwd)
spec=$here/spec.json
svg=$here/card-k3sm-io-k3sm.svg
readme=$here/../../README.md

# Plain-text sed: 'v<digits>.<digits>.<digits> PRE-RELEASE' keeps its label.
sed "s/v[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]* PRE-RELEASE/$ver PRE-RELEASE/" "$spec" >"$spec.new" && mv "$spec.new" "$spec"
sed "s/v[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]* PRE-RELEASE/$ver PRE-RELEASE/" "$svg" >"$svg.new" && mv "$svg.new" "$svg"
sed "s/latest is v[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*, released [0-9-]*/latest is $ver, released $date/" "$readme" >"$readme.new" && mv "$readme.new" "$readme"

if command -v python3 >/dev/null 2>&1; then
	python3 -m json.tool "$spec" >/dev/null
	python3 -I -c 'import sys,xml.dom.minidom as m;m.parse(sys.argv[1])' "$svg"
elif command -v xmllint >/dev/null 2>&1; then
	xmllint --noout "$svg"
fi
echo "set $ver ($date) in spec.json, card-k3sm-io-k3sm.svg and profile/README.md"
