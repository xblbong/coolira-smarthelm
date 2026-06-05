# Coolira Smart Helm — Project Rules

## Overview
Coolira adalah proyek IoT smart helmet yang memantau suhu, kelembapan, dan risiko Malassezia di kulit kepala. Terdiri dari Flutter mobile app dan Node.js backend.

## Project Structure
```
coolira/
├── backend/          # Node.js + Express + Prisma (PostgreSQL/Supabase)
├── CLAUDE.md         # Aturan proyek ini
└── README.md
```

## Backend Rules
- **Runtime**: Node.js dengan TypeScript
- **Framework**: Express.js
- **ORM**: Prisma 7 (PostgreSQL)
- **Database**: Supabase (PostgreSQL)
- **Auth**: API key via header `x-api-key`
- **Dev command**: `cd backend && npm run dev`
- **DB push**: `cd backend && npm run db:push`
- **Prisma studio**: `cd backend && npm run db:studio`
- **Prisma 7 notes**: Koneksi DB ditangani via `prisma.config.ts` + `@prisma/adapter-pg`, bukan `url` di schema

## Conventions
- Gunakan **TypeScript** untuk semua file backend
- Route file: satu file per domain (`telemetry.ts`, `fan.ts`, `risk.ts`)
- Semua tabel pakai `snake_case` via `@map()` di Prisma
- Index pada `helmetId` dan `recordedAt` untuk query performant
- Error handling: try-catch di setiap route handler
- Response format: JSON dengan HTTP status yang sesuai

## Database Tables
1. `helmet_telemetry` — Suhu & kelembapan dari sensor DHT
2. `fan_status` — Status kipas (on/off, speed, auto mode)
3. `malassezia_risk` — Skor risiko Malassezia (0.0 - 1.0)

## ESP32 Integration
ESP32 mengirim data via HTTP POST ke endpoint `/api/telemetry`, `/api/fan`, `/api/risk` dengan header `x-api-key`.
