#!/bin/sh
# Carga el x86_64.so real en una JVM y comprueba qué campos de Build cambia.
cd "$(dirname "$0")" && rm -rf out && mkdir -p out/lib
J=$(dirname "$(find /usr/lib/jvm -name jni.h | head -1)")
g++ -std=c++17 -shared -fPIC -w -I"$J" -I"$J/linux" -Wl,-soname,liblog.so harness.cpp -o out/lib/liblog.so -ldl
: > out/e.c; gcc -shared out/e.c -Wl,-soname,libc.so -o out/lib/libc.so
javac -d out jv/Main.java jv/android/os/Build.java 2>/dev/null
cp -r ../module out/mod; sh out/mod/kamaleon.sh rebuild
LD_LIBRARY_PATH=$PWD/out/lib java -Xcheck:jni -cp out Main "$PWD/out/lib/liblog.so" "$PWD/../module/zygisk/x86_64.so" "$PWD/out/mod" 2>&1 | grep -v Picked | head -30
rm -rf out
