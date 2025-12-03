#!/bin/bash
set -e

OUTPUT_DIR=$(pwd)
LAYER_ZIP="$OUTPUT_DIR/clamav-layer.zip"

echo "Building ClamAV Lambda Layer Docker image..."
docker build -t clamav-layer-builder .

echo "Running container to create Lambda layer zip..."
docker run --rm -v $OUTPUT_DIR:/output clamav-layer-builder \
    bash -c "cp -r /opt /output/layer_tmp && cd /output/layer_tmp && zip -r $LAYER_ZIP ."

# Cleanup temp folder
rm -rf layer_tmp

echo "Done! Lambda layer zip created at $LAYER_ZIP"
