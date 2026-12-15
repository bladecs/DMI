# ERTMS/ETCS DMI

Antarmuka masinis modern berbasis Qt 6/QML untuk simulasi dan pengembangan
DMI ERTMS/ETCS.

## Fitur

- Tampilan Area A-G dengan layout responsif rasio 4:3
- Layout layar bergaya DMI referensi: speedometer mph di kiri, profil jarak vertikal di tengah, dan soft key di sisi kanan
- Circular speed gauge dan jarum kecepatan dengan status supervisi
- Status `NoS`, `IndS`, `OvS`, `WaS`, dan `IntS`
- Profil perencanaan lintasan dan area pesan
- Tombol sentuh `Main`, `Override`, `Data view`, `Spec`, dan `Settings`
- Backend C++ `SpeedProfileController` untuk data kecepatan dan status
- Suara peringatan serta efek klik melalui `QtMultimedia`
- Symbol ERA asli dari aset BMP pada `assets/symbols/`

## Persyaratan

- Qt 6.4 atau lebih baru
- CMake 3.16 atau lebih baru
- Komponen Qt Quick dan Qt Multimedia
- Kompiler C++17

## Build

```bash
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Debug
cmake --build build
./build/appdmi
```

## Struktur penting

```text
Main.qml                         Entrypoint UI aplikasi
main.cpp                         Memuat QML dan backend C++
SpeedProfileController.{h,cpp}   Model data kecepatan dan supervisi
qml/components/                 Komponen area DMI
qml/managers/                   Registry aset dan model QML
assets/symbols/                 Symbol ERA dalam format BMP
assets/sounds/                  Suara informasi, overspeed, warning, dan klik
```

## Pengujian simulasi

Buka menu melalui tombol soft key, kemudian pilih **Demo cycle** untuk
mengubah kecepatan secara berurutan ke status overspeed dan intervention.
Status intervention akan menampilkan indikator rem dan memutar alarm
perulangan.
