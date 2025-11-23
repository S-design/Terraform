#!/bin/bash
set -e

BUILD_DIR="./build"
LAMBDA_ZIP="$BUILD_DIR/lambda-package.zip"
CHECKSUM_FILE="$BUILD_DIR/source_checksum.txt"
FUNCTIONS_DIR="./functions"

mkdir -p $BUILD_DIR

SOURCE_CHECKSUM=$(find $FUNCTIONS_DIR -type d -name "node_modules" -prune -o -type f -exec sha256sum {} \; | sha256sum | awk '{print $1}')
echo "[INFO] Source checksum: $SOURCE_CHECKSUM"

if [ -f $CHECKSUM_FILE ]; then
  PREVIOUS_CHECKSUM=$(cat $CHECKSUM_FILE | tr -d '\n' | tr -d '\r') # Remove blank lines and whitespace
  echo "[INFO] Previous checksum: $PREVIOUS_CHECKSUM"
else
  echo "[INFO] Checksum file does not exist. Proceeding with build."
  PREVIOUS_CHECKSUM=""
fi

if [ "$SOURCE_CHECKSUM" == "$PREVIOUS_CHECKSUM" ] && [ -f $LAMBDA_ZIP ]; then
  echo "[INFO] Source files have not changed since the last build. Skipping build process."
  exit 0
fi

echo "[INFO] Removing any existing $LAMBDA_ZIP files..."
rm -f $LAMBDA_ZIP

echo "[INFO] Changing directory to $FUNCTIONS_DIR"
cd $FUNCTIONS_DIR

echo "[INFO] Installing npm dependencies..."
npm install

echo "[INFO] Building the project..."
npm run build

echo "[INFO] Pruning dev dependencies..."
npm prune --omit=dev

echo "[INFO] Creating deployment package zip (excluding .ts files)..."
zip -rq ../$LAMBDA_ZIP . -x "*.ts"

cd ..

echo "[INFO] Saving new checksum..."
echo $SOURCE_CHECKSUM > $CHECKSUM_FILE

echo "[INFO] Bundling complete."
echo "[INFO] Created deployment package: $LAMBDA_ZIP"
