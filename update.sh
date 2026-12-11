#!/usr/bin/env bash
set -euo pipefail

# Record a screen
if command -v wf-recorder >/dev/null 2>&1; then
  echo "[OK] The 1st update has already been uploaded"
else
  TMP_BUILD=$(mktemp -d)
  trap 'rm -rf "$TMP_BUILD"' EXIT
  cd "$TMP_BUILD"
  
  wget -O https://www.ffmpeg.org/releases/ffmpeg-9.1.tar.xz
  tar -xf ffmpeg-9.1.tar.xz
  cd ffmpeg-9.1
  
  ./configure --prefix=/usr \
              --enable-shared \
              --disable-static \
              --disable-doc \
              --enable-libdrm
  
  make -j$(nproc)
  sudo make install && sudo ldconfig
  
  cd ..
  
  wget https://github.com/ammen99/wf-recorder/archive/refs/tags/v0.6.0.tar.gz
  tar -xf wf-recorder-0.6.0.tar.gz
  cd wf-recorder-0.6.0

  sed -i 's/if (!codec->pix_fmts)/const enum AVPixelFormat *pix_fmts = nullptr;\n    avcodec_get_supported_config(nullptr, codec, AV_CODEC_CONFIG_PIX_FORMAT, 0, (const void**)\&pix_fmts, nullptr);\n    if (!pix_fmts)/; s/codec->pix_fmts/pix_fmts/g' src/frame-writer.cpp
  meson setup build --prefix=/usr
  
  ninja -C build
  sudo ninja -C build install

fi

FILE="/var/bps/version/version.txt"
INSTALL=0

if [[ -f "$FILE" ]]; then
    VERSION=$(tr -d '[:space:]' < "$FILE")
    if [[ "$VERSION" == "1" ]]; then
        echo "[OK] The 2nd update has already been uploaded"
    else 
        INSTALL=1
    fi
else
    INSTALL=1
fi

if [[ "$INSTALL" == "1" ]]; then
    URL="https://github.com/bypassOS-dev/storage_bypassOS/releases/download/packages/bps.tar.gz"
    TMP_DIR=$(mktemp -d)

    trap 'rm -rf "$TMP_DIR" "${TMP_BUILD:-}"' EXIT

    echo "[OK] Download update..."
    curl -fsSL "$URL" -o "$TMP_DIR/bps.tar.gz"

    echo "Extract bps..."
    tar -xzf "$TMP_DIR/bps.tar.gz" -C "$TMP_DIR"

    sudo install -m 755 "$TMP_DIR/usr/local/bin/bps" /usr/local/bin/bps

    sudo mkdir -p "$(dirname "$FILE")"
    echo "1" | sudo tee "$FILE" > /dev/null

    echo "[OK] Success!"
fi
