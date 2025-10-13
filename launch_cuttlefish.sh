#!/bin/bash
set -e

echo "==============================="
echo " 🚀 Starting Cuttlefish Auto Launch "
echo "==============================="

# Base directory for Jenkins user
CF_DIR="/var/lib/jenkins/Cuttlefish"
IMG_URL="https://storage.googleapis.com/android-build-public/aosp-main/aosp_cf_x86_64_phone-img-14085914.zip"
HOST_URL="https://storage.googleapis.com/android-cuttlefish/vsoc_x86_64/cvd-host_package.tar.gz"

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
if [ -f "$CF_DIR/cf/.cuttlefish_config.json" ]; then
  echo "🛑 Found existing emulator config, stopping it..."
  HOME=$CF_DIR ./bin/stop_cvd || echo "⚠️ Failed to stop previous instance, continuing..."
else
  echo "ℹ️ No existing emulator instance detected. Proceeding to launch."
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
