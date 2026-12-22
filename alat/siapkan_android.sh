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
cp alat/Pengingat.kt "$(dirname "$aktivitas")/Pengingat.kt"

# Izin notifikasi dan penerima pengingat.
python3 - "$manifes" <<'PY'
import sys
berkas = sys.argv[1]
isi = open(berkas).read()
izin = '    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />\n'
assert isi.count("    <application") == 1, "bagian application tidak ditemukan"
isi = isi.replace("    <application", izin + "    <application", 1)
penerima = '        <receiver android:name=".Pengingat" android:exported="false" />\n'
assert isi.count("    </application>") == 1, "akhir application tidak ditemukan"
isi = isi.replace("    </application>", penerima + "    </application>", 1)
open(berkas, "w").write(isi)
PY
grep -q 'android:name=".Pengingat"' "$manifes"

# Kunci yang sama setiap kali, supaya APK baru bisa dipasang di atas yang lama
# tanpa menghapus catatan toko. Ditulis langsung di pengaturan perakitan,
# karena kunci bawaan di folder rumah tidak selalu dipakai.
python3 - "$gradle" <<'PY'
import sys
berkas = sys.argv[1]
isi = open(berkas).read()
kunci = """    signingConfigs {
        getByName("debug") {
            storeFile = rootProject.file("../alat/kunci-uji.keystore")
            storePassword = "android"
            keyAlias = "androiddebugkey"
            keyPassword = "android"
        }
    }

    buildTypes {"""
assert isi.count("    buildTypes {") == 1, "bagian buildTypes tidak ditemukan"
isi = isi.replace("    buildTypes {", kunci, 1)
assert 'signingConfig = signingConfigs.getByName("debug")' in isi, "rilis tidak memakai kunci debug"
open(berkas, "w").write(isi)
PY
grep -q 'kunci-uji.keystore' "$gradle"
echo "Folder android siap."
