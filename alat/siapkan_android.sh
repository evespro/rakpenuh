#!/usr/bin/env bash
# Membuat folder android/ dengan nama, ikon, dan kunci Rakpenuh.
# Dijalankan otomatis oleh GitHub setiap kali merakit.
set -euo pipefail
cd "$(dirname "$0")/.."

flutter create . --platforms=android --org id.rakpenuh --project-name rakpenuh

gradle=android/app/build.gradle.kts
manifes=android/app/src/main/AndroidManifest.xml

# Versi uji punya identitas sendiri, terpisah dari versi Play Store nanti.
sed -i 's/applicationId = "[^"]*"/applicationId = "id.rakpenuh.uji"/' "$gradle"
grep -q 'applicationId = "id.rakpenuh.uji"' "$gradle"
sed -i 's/android:label="[^"]*"/android:label="Rakpenuh"/' "$manifes"
grep -q 'android:label="Rakpenuh"' "$manifes"

cp -r alat/ikon/. android/app/src/main/res/

# Pengenal suara untuk tombol mikrofon.
aktivitas=$(find android/app/src/main -name MainActivity.kt | head -n 1)
test -n "$aktivitas"
cp alat/MainActivity.kt "$aktivitas"

# Kunci yang sama setiap kali, supaya APK baru bisa dipasang di atas yang lama
# tanpa menghapus catatan toko.
mkdir -p "$HOME/.android"
cp alat/kunci-uji.keystore "$HOME/.android/debug.keystore"
echo "Folder android siap."
