#!/bin/bash -ex
# Build the Linux AppImage. Compiles inside the Ubuntu 24.04 Docker image, bundles the
# non-system shared libraries and CEGUI plugins, then packs AppDir with appimagetool.
# Result: BomBMania-<version>-x86_64.AppImage (VERSION env var, default "dev").

cd "$(dirname "$0")"
VERSION="${VERSION:-dev}"

docker build - -t bombmania-build:latest < Dockerfile

rm -rf build-appimage AppDir
mkdir -p build-appimage AppDir

docker run --rm -u $(id -u):$(id -g) -v $PWD:/src bombmania-build:latest bash -ex -c '
  cd /src/build-appimage
  cmake -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr /src
  make -j$(nproc)
  make install DESTDIR=/src/AppDir

  LIBDIR=/usr/lib/x86_64-linux-gnu
  mkdir -p /src/AppDir/usr/lib/cegui-0.8
  PLUGINS="$LIBDIR/cegui-0.8/libCEGUIExpatParser.so $LIBDIR/cegui-0.8/libCEGUISILLYImageCodec.so $LIBDIR/cegui-0.8/libCEGUICoreWindowRendererSet.so"
  cp $PLUGINS /src/AppDir/usr/lib/cegui-0.8/

  # Bundle everything except libs that must come from the host (libc, GL driver stack, X11,
  # C++ runtime - a newer host Mesa needs a newer libstdc++ than we could ship).
  for f in /src/AppDir/usr/bin/bombmania $PLUGINS; do ldd "$f"; done | awk "/=> \//{print \$3}" | sort -u |
    grep -v -E "/(ld-linux|libc|libm|libdl|librt|libpthread|libresolv|libutil|libstdc\+\+|libgcc_s|libGL|libGLX|libGLdispatch|libOpenGL|libEGL|libX11|libxcb|libXau|libXdmcp|libXext|libXi|libXrandr|libXxf86vm|libdrm)[.-]" |
    xargs -I{} cp -L {} /src/AppDir/usr/lib/
'

cp packaging/AppRun packaging/bombmania.desktop packaging/bombmania.png AppDir/
APPIMAGETOOL=.cache/appimagetool-x86_64.AppImage
if [ ! -x "$APPIMAGETOOL" ]; then
  mkdir -p .cache
  curl -fL -o "$APPIMAGETOOL" https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage
  chmod +x "$APPIMAGETOOL"
fi
ARCH=x86_64 APPIMAGE_EXTRACT_AND_RUN=1 "$APPIMAGETOOL" AppDir "BomBMania-$VERSION-x86_64.AppImage"
