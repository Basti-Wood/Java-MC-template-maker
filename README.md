# Java-MC-template-maker

Creates a Fabric mod, NeoForge mod or Paper/Spigot plugin project for Minecraft 26.x or 1.21.x, and builds it into a `.jar`.

Needs a JDK: **25** for Minecraft 26.x, **21** for 1.21.x.

## Create a project
Asks for type, Minecraft version, name, ID and package. Creates the project in the given folder (default: current folder).

    setup.bat [folder]      (Windows)
    ./setup.sh [folder]     (Linux/macOS)

## Build the .jar
Asks for the version number, then builds `build/libs/<id>-<version>.jar`.

    build.bat [project folder]
    ./build.sh [project folder]
