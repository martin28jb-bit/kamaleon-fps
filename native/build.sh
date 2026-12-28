#!/bin/sh
# Compila las librerías de Zygisk con clang + lld, sin necesitar el NDK.
set -e
cd "$(dirname "$0")"
JAVA_INC=${JAVA_INC:-$(dirname "$(find /usr/lib/jvm -name jni.h | head -1)")}
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
for x in arm64-v8a:aarch64-linux-android23 armeabi-v7a:armv7a-linux-androideabi23 x86_64:x86_64-linux-android23 x86:i686-linux-android23; do
  abi=${x%%:*}; C="clang -target ${x#*:} -nostdlib -fPIC -shared -fuse-ld=lld -Wl,-z,max-page-size=16384 -Wl,--hash-style=both"
  for l in c log; do $C -w -ffreestanding -fno-builtin -Wl,-soname,lib$l.so stub/lib$l.c -o "$T/lib$l.so"; done
  $C -std=c++17 -Os -Wall -Wextra -ffreestanding -nostdlibinc -fno-exceptions -fno-rtti -fno-threadsafe-statics \
    -fno-stack-protector -fvisibility=hidden -Iinc -I"$JAVA_INC" -I"$JAVA_INC/linux" module.cpp \
    -L"$T" -lc -llog -Wl,--no-undefined -Wl,-s -o ../module/zygisk/$abi.so
done
