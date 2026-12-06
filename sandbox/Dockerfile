# syntax=docker/dockerfile:1
# Universal Dev sandbox image — native-only builds, no web app, no Apple OS needed locally.
# Apple (.ipa/.dmg) targets are produced in a sandboxed macOS runner, NOT in this Linux image.
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV FLUTTER_HOME=/opt/flutter
ENV PATH="${FLUTTER_HOME}/bin:/usr/local/sbin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
ENV ANDROID_SDK_ROOT=/opt/android-sdk
ENV ANDROID_HOME=/opt/android-sdk

# ---- base + Linux native deps + Android/JDK toolchain (bypass) ----
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl ca-certificates git unzip zip xz-utils wget \
    clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libstdc++-12-dev \
    openjdk-17-jdk-headless \
    libsecret-1-dev libjsoncpp-dev libglu1-mesa \
  && rm -rf /var/lib/apt/lists/*

# ---- Flutter SDK (toolchain bypass) ----
ARG FLUTTER_VERSION=3.50.1
RUN git clone --depth 1 --branch ${FLUTTER_VERSION} https://github.com/flutter/flutter.git ${FLUTTER_HOME} \
  && flutter precache --universal --no-ios --no-macos \
  && flutter config --no-analytics

# ---- Android SDK + NDK (toolchain bypass) ----
RUN mkdir -p ${ANDROID_SDK_ROOT}/cmdline-tools \
  && cd /tmp \
  && wget -q https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip -O cmdline.zip \
  && unzip -q cmdline.zip -d ${ANDROID_SDK_ROOT}/cmdline-tools \
  && mv ${ANDROID_SDK_ROOT}/cmdline-tools/cmdline-tools ${ANDROID_SDK_ROOT}/cmdline-tools/latest \
  && rm cmdline.zip \
  && yes | ${ANDROID_SDK_ROOT}/cmdline-tools/latest/bin/sdkmanager --sdk_root=${ANDROID_SDK_ROOT} \
       "platform-tools" "platforms;android-35" "build-tools;35.0.1" "ndk;28.2.13676358" \
  && yes | ${ANDROID_SDK_ROOT}/cmdline-tools/latest/bin/sdkmanager --sdk_root=${ANDROID_SDK_ROOT} --licenses

WORKDIR /workspace
# Native-only. No `flutter build web`. Sandboxed. Output -> /out
ENTRYPOINT ["/bin/bash","-lc"]
CMD ["pwsh -File tool/universal-build.ps1 -AppDir /workspace/project -Targets all -OutDir /out"]
