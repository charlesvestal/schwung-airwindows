#!/bin/bash
# Install the Airwindows (clap) module to Move from a local build.
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

cd "$REPO_ROOT"

if [ ! -d "dist/clap" ]; then
    echo "Error: dist/clap not found. Run ./scripts/build.sh first."
    exit 1
fi

DEVICE="ableton@move.local"
BASE="/data/UserData/schwung"
DEST="$BASE/modules/audio_fx/clap"
STAGE="$BASE/modules/audio_fx/.clap-new"

echo "=== Installing Airwindows module ==="

# Copy into a staging folder, then swap it in with a rename. Copying over
# clap.so in place would rewrite a file Move may still have mapped, which
# crashes Move.
echo "Copying module to Move..."
ssh "$DEVICE" "rm -rf '$STAGE' && mkdir -p '$STAGE'"
scp -r dist/clap/* "$DEVICE:$STAGE/"
ssh "$DEVICE" "chmod -R a+rw '$STAGE' && rm -rf '$DEST.old' && { [ ! -d '$DEST' ] || mv '$DEST' '$DEST.old'; } && mv '$STAGE' '$DEST' && rm -rf '$DEST.old'"

# Install chain presets if there are any
if ls src/chain_patches/*.json >/dev/null 2>&1; then
    echo "Installing chain presets..."
    ssh "$DEVICE" "mkdir -p '$BASE/patches'"
    scp src/chain_patches/*.json "$DEVICE:$BASE/patches/"
fi

echo ""
echo "=== Install complete ==="
echo "Installed to: $DEST"
