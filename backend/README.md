# Coolira Smart Helm — Backend API

Backend REST API untuk smart helmet Coolira. Menerima data telemetri (suhu, kelembapan), status kipas, dan skor risiko Malassezia dari ESP32.

## Tech Stack
- **Runtime**: Node.js + TypeScript
- **Framework**: Express.js
- **ORM**: Prisma 7 (PostgreSQL)
- **Database**: Supabase (PostgreSQL)
- **Auth**: API key via header `x-api-key`

## Setup

### 1. Install dependencies
```bash
cd backend
npm install
```

### 2. Konfigurasi environment
```bash
cp .env.example .env
```

Edit `.env` — isi `DATABASE_URL` dengan connection string Supabase kamu:
```
DATABASE_URL="postgresql://postgres.[ref]:[password]@aws-0-[region].pooler.supabase.com:6543/postgres"
API_KEY="coolira-secret-key-change-me"
```

### 3. Push schema ke database
```bash
npm run db:push
```

### 4. Jalankan server
```bash
# Development (auto-reload)
npm run dev

# Production
npm run start
```

Server berjalan di `http://localhost:3000`

## API Endpoints

### Health Check (tanpa auth)
```
GET /health
```

### Telemetri (suhu & kelembapan)
```
POST   /api/telemetry                  — Kirim data telemetri
GET    /api/telemetry/:helmetId         — Riwayat telemetri
GET    /api/telemetry/:helmetId/latest  — Data terbaru
```

### Status Kipas
```
POST   /api/fan                         — Update status kipas
GET    /api/fan/:helmetId               — Riwayat status kipas
GET    /api/fan/:helmetId/latest        — Status terbaru
```

### Skor Risiko Malassezia
```
POST   /api/risk                        — Kirim skor risiko
GET    /api/risk/:helmetId              — Riwayat risiko
GET    /api/risk/:helmetId/latest       — Risiko terbaru
```

## Contoh Request

### Kirim telemetri
```bash
curl -X POST http://localhost:3000/api/telemetry \
  -H "Content-Type: application/json" \
  -H "x-api-key: coolira-secret-key-change-me" \
  -d '{
    "helmetId": "HELM-001",
    "temperature": 32.5,
    "humidity": 78.3,
    "heatIndex": 38.2
  }'
```

### Ambil data terbaru
```bash
curl -H "x-api-key: coolira-secret-key-change-me" \
  http://localhost:3000/api/telemetry/HELM-001/latest
```

## Database Management

```bash
npm run db:generate  # Generate Prisma client
npm run db:push      # Push schema ke DB
npm run db:migrate   # Buat migration
npm run db:studio    # Buka Prisma Studio (GUI)
```
