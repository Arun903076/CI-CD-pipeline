#!/bin/bash
set -e

echo "===================================================="
echo "🌟 Starting Automated Cuttlefish Emulator Launch"
echo "===================================================="

# ---------- CONFIGURATION ----------
CF_DIR="/var/lib/jenkins/Cuttlefish"
HOST_URL="https://storage.googleapis.com/android-cuttlefish/vsoc_x86_64/cvd-host_package.tar.gz"
IMG_URL="https://storage.googleapis.com/android-build-public/aosp-main/aosp_cf_x86_64_phone-img-12131223.zip"
# -----------------------------------

echo "🧹 Cleaning old setup..."
sudo rm -rf "$CF_DIR"
mkdir -p "$CF_DIR"
cd "$CF_DIR"

echo "📦 Downloading host package..."
wget -q "$HOST_URL" -O host_package.tar.gz
tar -xzf host_package.tar.gz
echo "✅ Host package extracted successfully."

echo "📦 Downloading Android build image..."
wget -q "$IMG_URL" -O aosp_cf.zip
unzip -q aosp_cf.zip -d ./cf
echo "✅ Android image extracted successfully."

# ---------- ENVIRONMENT VARIABLES ----------
export HOME="$CF_DIR"
export ANDROID_HOST_OUT="$CF_DIR"
export PATH="$CF_DIR/bin:$PATH"
# -------------------------------------------

echo "🚀 Launching Cuttlefish emulator..."

# stop previous instance if config exists
if [ -s "$CF_DIR/cf/.cuttlefish_config.json" ]; then
    echo "🛑 Stopping existing emulator..."
    HOME=$CF_DIR ./bin/stop_cvd || echo "⚠️ stop_cvd failed, continuing..."
else
    echo "ℹ️ No previous emulator found."
fi

# launch new emulator
set +e
HOME=$CF_DIR ./bin/launch_cvd --daemon > "$CF_DIR/launch.log" 2>&1
STATUS=$?
set -e

if [ $STATUS -ne 0 ]; then
    echo "❌ Emulator launch failed. Dumping last 40 log lines:"
    tail -n 40 "$CF_DIR/launch.log"
    exit 1
fi

sleep 15
echo "✅ Emulator launched successfully!"
echo "🌐 Access WebRTC UI at http://localhost:8444"
echo "===================================================="

