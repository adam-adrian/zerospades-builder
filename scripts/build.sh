#!/usr/bin/env bash
set -euo pipefail

# 1. Update keyring and install base packages
pacman -Sy --noconfirm archlinux-keyring
pacman -Su --noconfirm --needed git sudo pacman

# 2. Setup unprivileged builder user for makepkg
if ! id -u builder >/dev/null 2>&1; then
  useradd -m -s /bin/bash builder
  echo "builder ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/builder
  chmod 0440 /etc/sudoers.d/builder
fi

# Copy repository PKGBUILD to a clean builder workdir
rm -rf /tmp/build && mkdir -p /tmp/build
cp /workspace/PKGBUILD /tmp/build/
chown -R builder:builder /tmp/build

# 3. Build ZeroSpades as builder user
su builder -c '
  set -euo pipefail

  cd /tmp/build
  makepkg -s --noconfirm
  cp *.pkg.tar.zst /dist/

  # Generate pacman repository database
  cd /dist
  repo-add zerospades.db.tar.gz *.pkg.tar.zst

  # Ensure database files are regular files, not symlinks
  rm -f zerospades.db zerospades.files
  cp -a zerospades.db.tar.gz zerospades.db
  cp -a zerospades.files.tar.gz zerospades.files

  # Extract upstream build metadata
  cd /tmp/build/src/zerospades
  UPSTREAM_COMMIT=$(git rev-parse HEAD 2>/dev/null || echo "unknown")
  UPSTREAM_SHORT=$(git rev-parse --short HEAD 2>/dev/null || echo "unknown")
  UPSTREAM_MSG=$(git log -1 --pretty=%s 2>/dev/null || echo "")
  PKG_VER=$(ls /dist/zerospades-git-*.pkg.tar.zst | head -n1 | sed -E "s/.*zerospades-git-(.*)-x86_64\.pkg\.tar\.zst/\1/")
  BUILD_DATE=$(date -u "+%Y-%m-%d %H:%M UTC")

  echo "ZeroSpades Git ${PKG_VER} (x86-64-v3)" > /dist/release_title.txt

  if [ -n "${PREV_SHA:-}" ] && [ "${PREV_SHA}" != "${UPSTREAM_COMMIT}" ]; then
    COMPARE_LINE="* **Changes:** [View commits since previous build](https://github.com/zerospades/zerospades/compare/${PREV_SHA}...${UPSTREAM_COMMIT})"
  else
    COMPARE_LINE="* **Changes:** Initial build or commit unchanged"
  fi

  cat << EOF > /dist/release_notes.md
## ZeroSpades Git (${PKG_VER})

Automated pacman repository tracking zerospades/zerospades:main.

### Upstream Source
* **Commit:** [${UPSTREAM_SHORT}](https://github.com/zerospades/zerospades/commit/${UPSTREAM_COMMIT})
* **Message:** *${UPSTREAM_MSG}*
${COMPARE_LINE}
* **Arch Target:** x86-64-v3 (AVX2, BMI2, FMA)
* **Build Time:** ${BUILD_DATE}

### Pacman Configuration

Tambahkan ke \`/etc/pacman.conf\`:

\`\`\`ini
[zerospades]
SigLevel = Optional TrustAll
Server = https://github.com/${GITHUB_REPOSITORY}/releases/download/repo
\`\`\`

Sinkronkan dan pasang:
\`\`\`bash
sudo pacman -Sy zerospades-git
\`\`\`

### SHA256 Checksums
\`\`\`text
$(cd /dist && sha256sum *.pkg.tar.zst)
\`\`\`
EOF
'
