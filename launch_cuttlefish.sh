#!/bin/bash
set -e

echo "==============================="
echo " 🚀 Starting Cuttlefish Auto Launch "
echo "==============================="

# Base directory for Jenkins user
CF_DIR="/var/lib/jenkins/Cuttlefish"

HOST_URL="https://storage.googleapis.com/android-cuttlefish/vsoc_x86_64/cvd-host_package.tar.gz"
IMG_URL="https://storage.googleapis.com/android-build-public/aosp-main/aosp_cf_x86_64_phone-img-12131223.zip"
echo "🧹 Cleaning old setup..."
sudo rm -rf "$CF_DIR"
mkdir -p "$CF_DIR"
cd "$CF_DIR"

echo "📦 Downloading Cuttlefish host package..."
wget -q "$HOST_URL" -O host.tar.gz
tar -xzf host.tar.gz
echo "✅ Host package extracted successfully."

echo "📦 Downloading Android build image..."
wget -q "$IMG_URL" -O aosp_cf.zip
unzip -q aosp_cf.zip -d ./cf
echo "✅ Android build image extracted successfully."

# Environment setup
export HOME="$CF_DIR"
export ANDROID_HOST_OUT="$CF_DIR"
export PATH="$CF_DIR/bin:$PATH"

echo "🚀 Launching Cuttlefish emulator..."

# Check if configuration exists before attempting to stop
if [ ! -f "aosp_cf.zip" ]; then
  echo "📦 Downloading Android build image..."
  wget -q "$IMG_URL" -O aosp_cf.zip
  echo "✅ Android build image downloaded."
else
  echo "ℹ️ Using cached Android build image."
fi

# Launch emulator safely
echo "▶️ Executing launch_cvd..."
set +e
HOME=$CF_DIR ./bin/launch_cvd --daemon > "$CF_DIR/launch.log" 2>&1
STATUS=$?
set -e

if [ $STATUS -ne 0 ]; then
  echo "❌ Emulator launch failed. See $CF_DIR/launch.log"
  exit 1
fi

sleep 15
LOCALHOST_URL="http://localhost:8444"
echo "✅ Emulator launched successfully!"
echo "🌐 Expected UI: $LOCALHOST_URL"

echo "$LOCALHOST_URL" > "$CF_DIR/emulator_url.txt"
