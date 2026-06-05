import { Router, Request, Response } from "express";
import { prisma } from "../lib/prisma";

const router = Router();

/**
 * POST /api/fan
 * Update status kipas dari helm.
 */
router.post("/", async (req: Request, res: Response) => {
  try {
    const { helmetId, fanOn, fanSpeed, autoMode, recordedAt } = req.body;

    if (!helmetId || fanOn == null || fanSpeed == null) {
      res.status(400).json({
        error: "Field wajib: helmetId, fanOn, fanSpeed",
      });
      return;
    }

    const fanStatus = await prisma.fanStatus.create({
      data: {
        helmetId,
        fanOn: Boolean(fanOn),
        fanSpeed: parseInt(fanSpeed),
        autoMode: Boolean(autoMode) || false,
        recordedAt: recordedAt ? new Date(recordedAt) : new Date(),
      },
    });

    res.status(201).json(fanStatus);
  } catch (error) {
    console.error("Error creating fan status:", error);
    res.status(500).json({ error: "Gagal menyimpan status kipas" });
  }
});

/**
 * GET /api/fan/:helmetId
 * Ambil riwayat status kipas helm.
 */
router.get("/:helmetId", async (req: Request, res: Response) => {
  try {
    const { helmetId } = req.params;
    const page = parseInt(req.query.page as string) || 1;
    const limit = Math.min(parseInt(req.query.limit as string) || 50, 100);

    const data = await prisma.fanStatus.findMany({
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
    console.error("Error fetching fan status:", error);
    res.status(500).json({ error: "Gagal mengambil status kipas" });
  }
});

/**
 * GET /api/fan/:helmetId/latest
 * Ambil status kipas terbaru.
 */
router.get("/:helmetId/latest", async (req: Request, res: Response) => {
  try {
    const { helmetId } = req.params;

    const latest = await prisma.fanStatus.findFirst({
      where: { helmetId },
      orderBy: { recordedAt: "desc" },
    });

    if (!latest) {
      res.status(404).json({ error: "Status kipas tidak ditemukan" });
      return;
    }

    res.json(latest);
  } catch (error) {
    console.error("Error fetching latest fan status:", error);
    res.status(500).json({ error: "Gagal mengambil status kipas terbaru" });
  }
});

export default router;
