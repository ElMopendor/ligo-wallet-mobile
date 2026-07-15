#!/usr/bin/env bash

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="$PROJECT_ROOT/settings-env-files/develop/.env.develop"

echo "Building Ligo Wallet DEV release..."

if [[ ! -f "$ENV_FILE" ]]; then
  echo "Error: no se encontró el archivo de ambiente:"
  echo "$ENV_FILE"
  exit 1
fi


DART_DEFINES=(
  "--dart-define=ENV=dev"
)

while IFS='=' read -r key value || [[ -n "${key:-}" ]]; do
  # Remover posibles retornos de carro de Windows.
  key="${key//$'\r'/}"
  value="${value//$'\r'/}"

  # Ignorar líneas vacías y comentarios.
  [[ -z "$key" || "$key" =~ ^[[:space:]]*# ]] && continue

  DART_DEFINES+=("--dart-define=$key=$value")
done < "$ENV_FILE"

cd "$PROJECT_ROOT"

flutter clean
flutter pub get

flutter build apk \
  --release \
  "${DART_DEFINES[@]}"

APK_PATH="$PROJECT_ROOT/build/app/outputs/flutter-apk/app-release.apk"

if [[ ! -f "$APK_PATH" ]]; then
  echo "Error: Flutter terminó, pero no se encontró el APK:"
  echo "$APK_PATH"
  exit 1
fi

echo "Build DEV completado:"
echo "$APK_PATH"