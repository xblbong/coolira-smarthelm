import { Router, Request, Response } from "express";
import { prisma } from "../lib/prisma";

const router = Router();

/**
 * POST /api/telemetry
 * Kirim data telemetri baru (suhu & kelembapan) dari helm.
 */
router.post("/", async (req: Request, res: Response) => {
  try {
    const { helmetId, temperature, humidity, heatIndex, recordedAt } = req.body;

    if (!helmetId || temperature == null || humidity == null) {
      res.status(400).json({
        error: "Field wajib: helmetId, temperature, humidity",
      });
      return;
    }

    const telemetry = await prisma.helmetTelemetry.create({
      data: {
        helmetId,
        temperature: parseFloat(temperature),
        humidity: parseFloat(humidity),
        heatIndex: heatIndex ? parseFloat(heatIndex) : null,
        recordedAt: recordedAt ? new Date(recordedAt) : new Date(),
      },
    });

    res.status(201).json(telemetry);
  } catch (error) {
    console.error("Error creating telemetry:", error);
    res.status(500).json({ error: "Gagal menyimpan telemetri" });
  }
});

/**
 * GET /api/telemetry/:helmetId
 * Ambil riwayat telemetri helm (pagination).
 */
router.get("/:helmetId", async (req: Request, res: Response) => {
  try {
    const { helmetId } = req.params;
    const page = parseInt(req.query.page as string) || 1;
    const limit = Math.min(parseInt(req.query.limit as string) || 50, 100);

    const data = await prisma.helmetTelemetry.findMany({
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
    console.error("Error fetching telemetry:", error);
    res.status(500).json({ error: "Gagal mengambil telemetri" });
  }
});

/**
 * GET /api/telemetry/:helmetId/latest
 * Ambil data telemetri terbaru untuk helm tertentu.
 */
router.get("/:helmetId/latest", async (req: Request, res: Response) => {
  try {
    const { helmetId } = req.params;

    const latest = await prisma.helmetTelemetry.findFirst({
      where: { helmetId },
      orderBy: { recordedAt: "desc" },
    });

    if (!latest) {
      res.status(404).json({ error: "Data telemetri tidak ditemukan" });
      return;
    }

    res.json(latest);
  } catch (error) {
    console.error("Error fetching latest telemetry:", error);
    res.status(500).json({ error: "Gagal mengambil telemetri terbaru" });
  }
});

export default router;
