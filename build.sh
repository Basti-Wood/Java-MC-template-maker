#!/bin/sh
# Builds the .jar.  Usage: ./build.sh [project folder]  (default: current folder)
cd "${1:-.}" || exit 1
CUR=$(sed -n 's/^version=//p' gradle.properties)
printf "Version [%s]: " "$CUR"; read -r V; V=${V:-$CUR}
sed -i.bak "s/^version=.*/version=$V/" gradle.properties && rm gradle.properties.bak
sh ./gradlew build || exit 1
echo "Built: $(pwd)/$(ls build/libs/*-"$V".jar)"
