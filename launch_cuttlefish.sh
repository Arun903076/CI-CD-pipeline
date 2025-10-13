#!/bin/bash
set -e

echo "===================================================="
echo "🌟 Starting Automated Cuttlefish Emulator Launch"
echo "===================================================="
echo "👤 Running as user: $(whoami)"
echo "📂 Workspace: /var/lib/jenkins/Cuttlefish"
echo "🐚 Shell in use: $SHELL"
echo "----------------------------------------------------"

CF_DIR="/var/lib/jenkins/Cuttlefish"
IMG_URL="https://storage.googleapis.com/android-build-public/aosp-main/aosp_cf_x86_64_phone-img-12131223.zip"
HOST_URL="https://storage.googleapis.com/android-cuttlefish/vsoc_x86_64/cvd-host_package.tar.gz"

# clean environment
echo "🧹 Removing old directories..."
sudo rm -rf "$CF_DIR"
mkdir -p "$CF_DIR"
cd "$CF_DIR"

# download and extract host package
echo "📦 Downloading Cuttlefish host package..."
wget -q "$HOST_URL" -O host_package.tar.gz
tar -xzf host_package.tar.gz
echo "✅ Host package extracted successfully."

# download and extract Android build image
echo "📦 Downloading Android build image..."
wget -q "$IMG_URL" -O aosp_cf.zip
unzip -q aosp_cf.zip -d ./cf
echo "✅ Android build image extracted successfully."

# environment setup
export HOME="$CF_DIR"
export ANDROID_HOST_OUT="$CF_DIR"
export PATH="$CF_DIR/bin:$PATH"

echo "----------------------------------------------------"
echo "🚀 Launching Cuttlefish emulator..."

# stop any old instance safely
if [ -s "$CF_DIR/cf/.cuttlefish_config.json" ]; then
    echo "🛑 Found previous config. Stopping old emulator..."
    HOME=$CF_DIR ./bin/stop_cvd || echo "⚠️ stop_cvd failed; continuing."
else
    echo "ℹ️ No previous emulator detected. Skipping stop_cvd."
fi

# launch emulator
set +e
HOME=$CF_DIR ./bin/launch_cvd --daemon > "$CF_DIR/launch.log" 2>&1
STATUS=$?
set -e

if [ $STATUS -ne 0 ]; then
    echo "❌ Emulator launch failed. See $CF_DIR/launch.log"
    exit 1
fi

sleep 15
echo "✅ Emulator launched successfully!"
echo "🌐 Access at: http://localhost:8444"
echo "===================================================="

