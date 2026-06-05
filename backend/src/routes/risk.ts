import { Router, Request, Response } from "express";
import { prisma } from "../lib/prisma";
import { RiskLevel } from "@prisma/client";

const router = Router();

/**
 * POST /api/risk
 * Kirim skor risiko Malassezia dari helm.
 */
router.post("/", async (req: Request, res: Response) => {
  try {
    const { helmetId, riskScore, temperature, humidity, recordedAt } = req.body;

    if (!helmetId || riskScore == null || temperature == null || humidity == null) {
      res.status(400).json({
        error: "Field wajib: helmetId, riskScore, temperature, humidity",
      });
      return;
    }

    const score = parseFloat(riskScore);

    // Tentukan risk level otomatis berdasarkan skor
    let riskLevel: RiskLevel;
    if (score < 0.25) {
      riskLevel = RiskLevel.LOW;
    } else if (score < 0.50) {
      riskLevel = RiskLevel.MEDIUM;
    } else if (score < 0.75) {
      riskLevel = RiskLevel.HIGH;
    } else {
      riskLevel = RiskLevel.CRITICAL;
    }

    const risk = await prisma.malasseziaRisk.create({
      data: {
        helmetId,
        riskScore: score,
        riskLevel,
        temperature: parseFloat(temperature),
        humidity: parseFloat(humidity),
        recordedAt: recordedAt ? new Date(recordedAt) : new Date(),
      },
    });

    res.status(201).json(risk);
  } catch (error) {
    console.error("Error creating risk score:", error);
    res.status(500).json({ error: "Gagal menyimpan skor risiko" });
  }
});

/**
 * GET /api/risk/:helmetId
 * Ambil riwayat skor risiko Malassezia helm.
 */
router.get("/:helmetId", async (req: Request, res: Response) => {
  try {
    const { helmetId } = req.params;
    const page = parseInt(req.query.page as string) || 1;
    const limit = Math.min(parseInt(req.query.limit as string) || 50, 100);

    const data = await prisma.malasseziaRisk.findMany({
      where: { helmetId },
      orderBy: { recordedAt: "desc" },
      skip: (page - 1) * limit,
      take: limit,
    });

    res.json({
      data,
      pagination: { page, limit },
    });
  } catch (error) {
    console.error("Error fetching risk scores:", error);
    res.status(500).json({ error: "Gagal mengambil skor risiko" });
  }
});

/**
 * GET /api/risk/:helmetId/latest
 * Ambil skor risiko terbaru.
 */
router.get("/:helmetId/latest", async (req: Request, res: Response) => {
  try {
    const { helmetId } = req.params;

    const latest = await prisma.malasseziaRisk.findFirst({
      where: { helmetId },
      orderBy: { recordedAt: "desc" },
    });

    if (!latest) {
      res.status(404).json({ error: "Skor risiko tidak ditemukan" });
      return;
    }

    res.json(latest);
  } catch (error) {
    console.error("Error fetching latest risk score:", error);
    res.status(500).json({ error: "Gagal mengambil skor risiko terbaru" });
  }
});

export default router;
