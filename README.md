# Digital Door Lock — Nexys A7 (VHDL)

Final project **Digital System (CPEN6265010)**, BINUS University.
Kunci pintu digital berbasis FPGA Nexys A7-100T: password 8 digit BCD dimasukkan lewat
switch dalam dua tahap, hasilnya ditampilkan di LED dan 7-segment.

## Fitur

- Password **8 digit BCD** (default `1328 1328`), dimasukkan 2 tahap × 4 digit
- Tampilan digit yang sedang dimasukkan di 7-segment (8 digit, multiplexing)
- Tulisan **bEnAr** (5 detik) atau **SALAH** di 7-segment
- LED indikator benar / salah
- **Auto-lock** setelah 5 detik
- **Override** dari dalam (tombol)

## Cara pakai

| Langkah | Aksi |
|---|---|
| 1 | Set SW15–SW0 = 4 digit pertama (BCD), tekan **BTNR** (Simpan) |
| 2 | Set SW15–SW0 = 4 digit terakhir, tekan **BTNC** (Cek) |
| 3 | Benar → LD0 + "bEnAr" 5 detik. Salah → LD1 + "SALAH" (selama tombol ditahan) |
| — | **BTNU** = buka dari dalam, **BTND** = reset display & hapus simpanan |

## Struktur

```
doorlockDBF.xpr                       Project Vivado (buka file ini)
doorlockDBF.srcs/sources_1/new/
  doorlockdbff.vhd                    Top-level: entity Kunci
  clk_gen_code.vhd                    Clock divider 100 MHz -> 1 kHz  (Percobaan 10)
  Ring8bit_code.vhd                   Ring counter pemilih anoda      (Percobaan 10)
  sevsegdec.vhd                       Decoder BCD -> 7-segment         (Percobaan 8)
doorlockDBF.srcs/constrs_1/new/
  doorlockDBF.xdc                     Pin mapping Nexys A7
bitstream/Kunci.bit                   Bitstream siap di-program
```

## Blok diagram

```
CLK 100MHz ─► clk_gen_code ─1kHz─► Ring8bit_code ───────────────────► AN[7:0]
                                        │ pilih digit
SW[15:0] ──┬─► Register simpanan ──► MUX 8→1 ─► sevsegdec ─┐
           │   (load saat BTNR)                           ├─► seg[7:0]
           │                         pola huruf bEnAr/SALAH ┘
           └─► Comparator 32 bit ─► Timer 5 s ─► LD0 / LD1
BTNC, BTNU, BTND ─┘
```

## Build

1. Buka `doorlockDBF.xpr` di Vivado
2. Pastikan `Kunci` = top module
3. Generate Bitstream → Program Device
   (atau langsung program `bitstream/Kunci.bit`)
