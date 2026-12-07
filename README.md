# Lampu Lalu Lintas 3 LED + Hitung Mundur 2 Digit

Tugas project akhir mata kuliah Sistem Mikroprosesor. Isinya simulasi lampu lalu lintas pakai 3 LED dan tampilan hitung mundur 2 digit seven-segment, dibuat di Proteus.

Rangkaian yang sama saya buat dalam dua versi supaya kelihatan bedanya mikrokontroler AVR dan 8051:

- **Arduino Uno** (ATmega328P), programnya ditulis pakai bahasa C di Arduino IDE
- **AT89C51** (8051), programnya ditulis pakai assembly

Dua-duanya jalan dengan urutan yang sama: merah 10 detik, hijau 10 detik, kuning 3 detik, lalu balik lagi ke merah. Selama tiap fase, seven-segment nampilin sisa detiknya.

## Kenapa seven-segmentnya kedip-kedip kalau direkam

Sebenarnya cuma satu port segmen yang dipakai untuk dua digit, jadi digit puluhan dan satuan nggak mungkin nyala barengan. Yang dilakukan program: nyalakan puluhan 5 ms, matikan, nyalakan satuan 5 ms, matikan, ulang terus. Karena cepat, mata kita melihat dua-duanya nyala sekaligus. Ini yang disebut multiplexing.

## Pin yang dipakai

Arduino Uno: segmen A sampai DP di pin 9, 8, 7, 6, 5, 4, 3, 2. Digit puluhan di pin 1 dan satuan di pin 0, dua-duanya aktif LOW. LED merah di A0, kuning di A1, hijau di A2.

AT89C51: segmen A sampai DP di P0 (common cathode, aktif HIGH). Digit puluhan di P3.4 dan satuan di P3.5, aktif LOW. LED merah di P1.0, kuning di P1.1, hijau di P1.2. Kristalnya 12 MHz.

## Isi folder

- `arduino_uno.c` - program versi Arduino
- `arduino_uno.hex` - hasil compile-nya, ini yang dibaca Proteus
- `ARDUINO_UNO.pdsprj` - rangkaian Proteus versi Arduino
- `at89c51.asm` - program versi 8051
- `at89c51.hex` - hasil compile-nya
- `AT89C51.pdsprj` - rangkaian Proteus versi AT89C51
- `*.workspace` dan `Last Loaded *.pdsbak` - file bawaan Proteus (posisi jendela sama backup otomatis), nggak penting tapi ikut kebawa waktu disimpan

## Cara menjalankan

Butuh Proteus 8. Kalau cuma mau lihat simulasinya, file `.hex` sudah ada, jadi nggak perlu compile ulang.

Versi Arduino:

1. Buka `ARDUINO_UNO.pdsprj`
2. Klik dua kali komponen Arduino Uno, isi Program File dengan `arduino_uno.hex`
3. Tekan tombol play

Versi AT89C51:

1. Buka `AT89C51.pdsprj`
2. Klik dua kali komponen AT89C51, isi Program File dengan `at89c51.hex`, dan Clock Frequency isi `12MHz`
3. Tekan tombol play

Kalau mau compile ulang: file `.c` dibuka di Arduino IDE dengan board Arduino Uno lalu ambil file hex-nya, sedangkan `.asm` di-compile pakai MIDE-51 atau ASEM-51.

## Catatan pengerjaan

Tabel seven-segment yang dipakai susunan common cathode aktif HIGH, isinya `3F 06 5B 4F 66 6D 7D 07 7F 6F` untuk angka 0 sampai 9. Urutan bitnya A B C D E F G DP.

Di versi assembly, delay 5 ms dibikin pakai Timer0 mode 1. Hitungannya 65536 - 5000 = 60536, atau EC78H, ditulis ke TH0 dan TL0. Satu detik itu 100 kali refresh, dan satu refresh = 2 digit x 5 ms. Nilai hitung mundurnya disimpan di alamat 30H, terus dibagi 10 pakai instruksi DIV AB buat misahin puluhan sama satuan.

Di versi Arduino patokannya `millis()`, jadi tiap detik tetap mendekati 1 detik walaupun waktu refresh-nya bergeser sedikit.

---

Filadelvia
