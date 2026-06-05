import { Request, Response, NextFunction } from "express";

/**
 * Middleware: Validasi API key dari header `x-api-key`.
 * Digunakan oleh ESP32/helm untuk autentikasi sederhana.
 */
export function apiKeyAuth(req: Request, res: Response, next: NextFunction): void {
  const apiKey = req.headers["x-api-key"];
  const validKey = process.env.API_KEY;

  if (!validKey) {
    console.error("⚠️  API_KEY tidak diset di environment!");
    res.status(500).json({ error: "Server configuration error" });
    return;
  }

  if (!apiKey || apiKey !== validKey) {
    res.status(401).json({ error: "Unauthorized — API key tidak valid" });
    return;
  }

  next();
}
