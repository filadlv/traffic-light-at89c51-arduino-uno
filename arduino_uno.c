// Lampu lalu lintas 3 LED + hitung mundur 7-segment 2 digit
// Arduino Uno (Proteus) - common cathode
// Urutan: MERAH 10 dtk -> HIJAU 10 dtk -> KUNING 3 dtk -> ulang
//
// Sesuai rangkaian Proteus:
//   P0.0..P0.7 (A,B,C,D,E,F,G,DP) -> pin 9,8,7,6,5,4,3,2
//   P3.4 (digit puluhan)          -> pin 1
//   P3.5 (digit satuan)           -> pin 0
//   P1.0 (merah)  -> A0
//   P1.1 (kuning) -> A1
//   P1.2 (hijau)  -> A2

// Segmen A,B,C,D,E,F,G,DP
const byte segPins[8] = {9, 8, 7, 6, 5, 4, 3, 2};
// Pemilih digit (aktif LOW): puluhan, satuan
const byte digPins[2] = {1, 0};

const byte LED_MERAH  = A0;
const byte LED_KUNING = A1;
const byte LED_HIJAU  = A2;

// Tabel 0-9 (sama dengan TABEL7SEG di assembly)
const byte tabel7seg[10] = {
  0x3F, 0x06, 0x5B, 0x4F, 0x66,
  0x6D, 0x7D, 0x07, 0x7F, 0x6F
};

void tulisSegmen(byte pola) {
  for (byte i = 0; i < 8; i++) {
    digitalWrite(segPins[i], (pola >> i) & 1);
  }
}

// Tampilkan angka selama 1 detik dengan multiplexing
void tampilkan1Detik(int angka) {
  byte digit[2] = {(byte)(angka / 10), (byte)(angka % 10)};
  unsigned long mulai = millis();
  while (millis() - mulai < 1000) {
    for (byte d = 0; d < 2; d++) {
      tulisSegmen(tabel7seg[digit[d]]);
      digitalWrite(digPins[d], LOW);   // digit ON
      delay(5);
      digitalWrite(digPins[d], HIGH);  // digit OFF
    }
  }
}

void fase(byte ledAktif, int detik) {
  digitalWrite(LED_MERAH,  ledAktif == LED_MERAH);
  digitalWrite(LED_KUNING, ledAktif == LED_KUNING);
  digitalWrite(LED_HIJAU,  ledAktif == LED_HIJAU);
  for (int i = detik; i >= 1; i--) {
    tampilkan1Detik(i);
  }
}

void setup() {
  for (byte i = 0; i < 8; i++) pinMode(segPins[i], OUTPUT);
  for (byte i = 0; i < 2; i++) {
    pinMode(digPins[i], OUTPUT);
    digitalWrite(digPins[i], HIGH);   // kedua digit mati
  }
  pinMode(LED_MERAH, OUTPUT);
  pinMode(LED_KUNING, OUTPUT);
  pinMode(LED_HIJAU, OUTPUT);
}

void loop() {
  fase(LED_MERAH, 10);
  fase(LED_HIJAU, 10);
  fase(LED_KUNING, 3);
}
