#!/bin/sh
# Creates a Minecraft mod/plugin project.  Usage: ./setup.sh [folder]  (default: current folder)
set -e
T=$(cd "$(dirname "$0")/templates" && pwd)
DIR=${1:-.}
[ -e "$DIR/build.gradle" ] && { echo "$DIR already contains a project"; exit 1; }

ask() { printf "%s [%s]: " "$1" "$2" >&2; read -r a; echo "${a:-$2}"; }
# get URL REGEX -> first capture group of the last match
get() {
  r=$(curl -fsSL "$1" | grep -oE "$2" | tail -n1 | sed -E "s#$2#\1#")
  [ -n "$r" ] || { echo "No version found for Minecraft $MC at $1" >&2; exit 1; }
  echo "$r"
}

echo "1 = Fabric mod, 2 = NeoForge mod, 3 = Paper/Spigot plugin"
TYPE=$(ask "Type" 1)
MC=$(ask "Minecraft version" 26.3)
NAME=$(ask "Name" "My Mod")
ID=$(ask "ID (lowercase, no spaces)" mymod)
PACKAGE=$(ask "Package" "com.example.$ID")

case $MC in 1.*) JAVA=21 ;; *) JAVA=25 ;; esac

case $TYPE in
1) P=fabric
   M=https://maven.fabricmc.net/net/fabricmc
   LOADER=$(get $M/fabric-loader/maven-metadata.xml '<version>([0-9]+\.[0-9]+\.[0-9]+)</version>')
   FAPI=$(get $M/fabric-api/fabric-api/maven-metadata.xml "<version>([0-9.]+\+$MC)</version>")
   case $MC in
   1.*) LOOM=net.fabricmc.fabric-loom-remap IMPL=modImplementation MAPPINGS='mappings loom.officialMojangMappings()' ;;
   *)   LOOM=net.fabricmc.fabric-loom IMPL=implementation MAPPINGS= ;;
   esac ;;
2) P=neoforge
   # 1.21 -> 21.0, 1.21.1 -> 21.1, 26.3 -> 26.3.0, 26.1.2 -> 26.1.2
   case $MC in *.*.*) V=$MC ;; *) V=$MC.0 ;; esac
   V=${V#1.}
   NEOFORGE=$(get https://maven.neoforged.net/releases/net/neoforged/neoforge/maven-metadata.xml "<version>($V\.[0-9]+(-beta)?)</version>") ;;
3) P=paper
   case $MC in
   1.*) PAPER=$MC-R0.1-SNAPSHOT ;;
   *)   PAPER=$(get https://repo.papermc.io/repository/maven-public/io/papermc/paper/paper-api/maven-metadata.xml "<version>($MC\.build\.[0-9]+-[a-z]+)</version>") ;;
   esac ;;
*) echo "Unknown type"; exit 1 ;;
esac

mkdir -p "$DIR"
cp -R "$T/common/." "$T/$P/." "$DIR/"
PKGDIR="$DIR/src/main/java/$(echo "$PACKAGE" | tr . /)"
mkdir -p "$PKGDIR"
mv "$DIR/src/main/java/Main.java" "$PKGDIR/"
find "$DIR/src" "$DIR/settings.gradle" "$DIR/build.gradle" -type f | while read -r f; do
  sed -i.bak -e "s|@NAME@|$NAME|g" -e "s|@ID@|$ID|g" -e "s|@PACKAGE@|$PACKAGE|g" \
    -e "s|@MC@|$MC|g" -e "s|@JAVA@|$JAVA|g" -e "s|@LOADER@|$LOADER|g" -e "s|@FAPI@|$FAPI|g" \
    -e "s|@LOOM@|$LOOM|g" -e "s|@IMPL@|$IMPL|g" -e "s|@MAPPINGS@|$MAPPINGS|g" \
    -e "s|@NEOFORGE@|$NEOFORGE|g" -e "s|@PAPER@|$PAPER|g" "$f"
  rm "$f.bak"
done
chmod +x "$DIR/gradlew"
echo "Created $P project for Minecraft $MC in $DIR (needs JDK $JAVA). Build it with: build.sh $DIR"
