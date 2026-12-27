#!/usr/bin/env bash
# Adds Maven mirrors to Flutter's own Gradle plugin build. The app project already
# has mirrors, but the included flutter_tools/gradle build resolves its plugins
# from Maven Central and can hit HTTP 429 on shared CI IPs.
set -euo pipefail
[[ "${DSH_MAVEN_MIRRORS:-1}" != 0 ]] || exit 0
if ! command -v flutter >/dev/null 2>&1; then
  echo "patch-flutter-gradle-mirrors: flutter not on PATH, skipping" >&2
  exit 0
fi
root="${FLUTTER_ROOT:-$(dirname "$(dirname "$(readlink -f "$(command -v flutter)")")")}" 
settings="$root/packages/flutter_tools/gradle/settings.gradle.kts"
[[ -f "$settings" ]] || exit 0
if grep -q 'maven.aliyun.com' "$settings"; then
  exit 0
fi
cat > "$settings" <<'SETTINGS_EOF'
pluginManagement {
    repositories {
        maven { url = uri("https://maven.aliyun.com/repository/gradle-plugin") }
        maven { url = uri("https://maven.aliyun.com/repository/google") }
        gradlePluginPortal()
        google()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        maven { url = uri("https://maven.aliyun.com/repository/google") }
        maven { url = uri("https://maven.aliyun.com/repository/public") }
        google()
        mavenCentral()
    }
}
SETTINGS_EOF
echo "patch-flutter-gradle-mirrors: enabled Aliyun mirrors in $settings" >&2
