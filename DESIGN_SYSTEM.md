# Coolira Design System

## Overview
Design system untuk aplikasi Coolira Smart Helmet — monitoring suhu, kelembapan, dan risiko Malassezia. Menggunakan gaya **Clean Light** dengan aksen warna yang informatif untuk status alert.

---

## Colors

### Brand
| Token | Hex | Kegunaan |
|---|---|---|
| `primary` | `#1A73E8` | Warna utama app, tombol, link |
| `primaryDark` | `#1558B0` | Primary state: pressed, active |
| `primaryLight` | `#E8F0FE` | Primary background, chip selected |
| `secondary` | `#00BFA5` | Aksen — kipas, status aktif, cooling |
| `secondaryDark` | `#009688` | Secondary state: pressed |
| `secondaryLight` | `#E0F7FA` | Secondary background |

### Background & Surface
| Token | Hex | Kegunaan |
|---|---|---|
| `background` | `#FAFBFC` | Halaman utama background |
| `surface` | `#FFFFFF` | Card, dialog, bottom sheet |
| `surfaceVariant` | `#F1F3F4` | Input field, chip, section bg |
| `divider` | `#E0E0E0` | Garis pemisah |

### Text
| Token | Hex | Kegunaan |
|---|---|---|
| `textPrimary` | `#1F2937` | Judul, body utama |
| `textSecondary` | `#6B7280` | Subtitle, deskripsi |
| `textTertiary` | `#9CA3AF` | Placeholder, hint |
| `textOnPrimary` | `#FFFFFF` | Teks di atas primary bg |
| `textOnSecondary` | `#FFFFFF` | Teks di atas secondary bg |

### Heat Index Alert (4 Level)
| Level | Token | Hex | Range | Ikon |
|---|---|---|---|---|
| Caution | `heatCaution` | `#F9A825` | ≥27°C | ⚠️ |
| Extreme Caution | `heatExtremeCaution` | `#FF8F00` | ≥32°C | 🔶 |
| Danger | `heatDanger` | `#E53935` | ≥39°C | 🔴 |
| Extreme Danger | `heatExtremeDanger` | `#6A1B9A` | ≥52°C | 💀 |

### Solar / UV Index
| Level | Token | Hex | UV Range |
|---|---|---|---|
| Low | `solarLow` | `#4CAF50` | 0-2 |
| Moderate | `solarModerate` | `#FF9800` | 3-5 |
| High | `solarHigh` | `#F44336` | 6-7 |
| Very High | `solarVeryHigh` | `#9C27B0` | 8-10 |
| Extreme | `solarExtreme` | `#6A1B9A` | 11+ |

### Fan Status
| Status | Token | Hex |
|---|---|---|
| On | `fanOn` | `#00BFA5` |
| Off | `fanOff` | `#9CA3AF` |
| Auto | `fanAuto` | `#1A73E8` |

### System
| Token | Hex | Kegunaan |
|---|---|---|
| `success` | `#4CAF50` | Berhasil, aman, terkoneksi |
| `warning` | `#FF9800` | Peringatan, perlu perhatian |
| `error` | `#E53935` | Error, bahaya, terputus |
| `info` | `#2196F3` | Informasi, tips |

---

## Typography

Font: **JetBrains Mono** (Google Fonts)
Style: Monospace — konsisten dengan nuansa teknis/IoT.

### Line-Height Calculation (Flutter)
Flutter `height` = CSS line-height ÷ font-size.
Contoh: font 16px, line-height 24px → `height: 1.5`

### Text Styles
| Style | Size | Weight | Line-Height | Flutter `height` | Kegunaan |
|---|---|---|---|---|---|
| `h1` | 28px | Bold (700) | 36px | 1.29 | Judul halaman |
| `h2` | 24px | Bold (700) | 32px | 1.33 | Section title |
| `h3` | 20px | SemiBold (600) | 28px | 1.40 | Card title |
| `body1` | 16px | Regular (400) | 24px | 1.50 | Teks utama |
| `body2` | 14px | Regular (400) | 20px | 1.43 | Teks sekunder |
| `caption` | 12px | Regular (400) | 16px | 1.33 | Label kecil, timestamp |
| `overline` | 10px | Medium (500) | 14px | 1.40 | Label atas, badge |
| `gaugeValue` | 48px | Bold (700) | 56px | 1.17 | Angka pada gauge |
| `gaugeLabel` | 14px | Medium (500) | 18px | 1.29 | Label pada gauge |

---

## Spacing

| Token | Value | Kegunaan |
|---|---|---|
| `xs` | 4px | Gap kecil, padding icon |
| `sm` | 8px | Gap antar elemen kecil |
| `md` | 12px | Gap antar komponen |
| `lg` | 16px | Padding card, section gap |
| `xl` | 24px | Padding halaman, section divider |
| `xxl` | 32px | Gap besar antar section |
| `xxxl` | 48px | Spacing hero / empty state |

---

## Border Radius

| Token | Value | Kegunaan |
|---|---|---|
| `radiusSm` | 8px | Card, chip |
| `radiusMd` | 12px | Button, input |
| `radiusLg` | 16px | Modal, bottom sheet |
| `radiusPill` | 999px | Badge, pill button |

---

## Elevation

| Token | Value | Kegunaan |
|---|---|---|
| `elevationNone` | 0 | Flat elements |
| `elevationLow` | 1 | Card default |
| `elevationMedium` | 2 | Card hover, raised button |
| `elevationHigh` | 4 | Modal, dialog, FAB |

---

## Shadows

| Nama | Kegunaan |
|---|---|
| `shadowCard` | Card default — subtle shadow |
| `shadowElevated` | Card hover, modal — deeper shadow |

---

## Gauge Design

### Arc Gauge (Semi-circle)
- **Sweep angle**: 180° (dari kiri ke kanan)
- **Stroke width**: 12px
- **Background track**: `surfaceVariant` (#F1F3F4)
- **Value arc**: Gradient dari primary ke secondary (atau alert color)
- **Value text**: `gaugeValue` style di tengah gauge
- **Label**: `gaugeLabel` style di bawah value
- **Ukuran**: 160x100px (width x height)

### Dual Gauge Layout
- 2 gauge bersebelahan (Suhu | Kelembapan)
- Spacing antar gauge: 16px
- Di bawah gauge: Heat Index badge

---

## Card Design

### Fan Speed Card
- **Background**: `surface` (#FFFFFF)
- **Border radius**: 8px
- **Elevation**: 1
- **Padding**: 16px
- **Konten**:
  - Ikon kipas (animated rotation saat ON)
  - Label "Fan Speed"
  - Progress bar (0-255 PWM → 0-100%)
  - Speed text: "75%"
  - Auto mode badge
  - Status indicator (On/Off/Auto)
