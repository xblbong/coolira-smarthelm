import dotenv from "dotenv";
dotenv.config();

import express from "express";
import cors from "cors";

import { apiKeyAuth } from "./middleware/apiKey";
import telemetryRoutes from "./routes/telemetry";
import fanRoutes from "./routes/fan";
import riskRoutes from "./routes/risk";

const app = express();
const PORT = process.env.PORT || 3000;

// ─────────────────────────────────────────────
// Middleware
// ─────────────────────────────────────────────

app.use(cors());
app.use(express.json());

// Health check (tanpa auth)
app.get("/health", (_req, res) => {
  res.json({ status: "ok", service: "coolira-backend", timestamp: new Date().toISOString() });
});

// Semua endpoint /api dilindungi API key
app.use("/api", apiKeyAuth);

// ─────────────────────────────────────────────
// Routes
// ─────────────────────────────────────────────

app.use("/api/telemetry", telemetryRoutes);
app.use("/api/fan", fanRoutes);
app.use("/api/risk", riskRoutes);

// 404 handler
app.use((_req, res) => {
  res.status(404).json({ error: "Endpoint tidak ditemukan" });
});

// ─────────────────────────────────────────────
// Start Server
// ─────────────────────────────────────────────

app.listen(PORT, () => {
  console.log(`🚀 Coolira Backend berjalan di http://localhost:${PORT}`);
  console.log(`📡 Health check: http://localhost:${PORT}/health`);
  console.log(`🔑 API key auth aktif untuk /api/*`);
});

export default app;
