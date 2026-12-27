#!/bin/bash -ex
# Cross-compile the Windows (x86_64) version with MinGW-w64 inside Docker.
# Result: dist-windows/bin/bombmania.exe (+ DLLs) and dist-windows/share/ (game data).
# Run the game with dist-windows/bin as the working directory.

cd "$(dirname "$0")"

docker build -f Dockerfile.windows -t bombmania-win:latest .

rm -rf build-windows dist-windows
mkdir -p build-windows dist-windows

docker run --rm -u $(id -u):$(id -g) -v $PWD:/src bombmania-win:latest bash -ex -c '
  cd /src/build-windows
  cmake -DCMAKE_TOOLCHAIN_FILE=/opt/toolchain.cmake -DCMAKE_PREFIX_PATH=/opt/mingw-deps \
        -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/ /src
  make -j$(nproc)
  make install DESTDIR=/src/dist-windows
  cp /opt/mingw-deps/bin/*.dll /src/dist-windows/bin/
  cp /usr/lib/gcc/x86_64-w64-mingw32/*-posix/libgcc_s_seh-1.dll \
     /usr/lib/gcc/x86_64-w64-mingw32/*-posix/libstdc++-6.dll \
     /usr/x86_64-w64-mingw32/lib/libwinpthread-1.dll /src/dist-windows/bin/
'
