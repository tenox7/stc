#!/bin/sh
# macsign.sh OS FILE: sign and notarize a macOS program of a release.
# goreleaser runs it for each program it builds (.goreleaser.yaml); for
# another OS it does nothing.
#
# DEV_ID is the name of the Developer ID certificate in the keychain,
# NOTARY_PROFILE the keychain profile of notarytool. "make release" gives
# both from .env. They, and the keys they name, stay on the Mac: nothing of
# them is in git or on GitHub.
set -e
os=$1
file=$2
[ "$os" = darwin ] || exit 0
if [ -z "$DEV_ID" ] || [ -z "$NOTARY_PROFILE" ]; then
	# A test build (goreleaser --snapshot), or a build by somebody else.
	echo "macsign: DEV_ID or NOTARY_PROFILE is not set: $file stays unsigned" >&2
	exit 0
fi
codesign --force --options runtime --timestamp --identifier com.github.tenox7.stc --sign "$DEV_ID" "$file"
# notarytool takes no bare program: it gets a zip. A bare program cannot
# hold the ticket (no staple): macOS asks Apple for it at the first start.
zip="${TMPDIR:-/tmp}/stc-notary-$$.zip"
ditto -c -k "$file" "$zip"
out=$(xcrun notarytool submit "$zip" --keychain-profile "$NOTARY_PROFILE" --wait 2>&1) || status=$?
unlink "$zip"
if [ -n "$status" ] || ! echo "$out" | grep -q 'status: Accepted'; then
	echo "$out" >&2
	echo "macsign: Apple did not accept $file" >&2
	exit 1
fi
codesign --verify --strict "$file"
echo "macsign: signed and notarized $file"
