import path from "node:path";
import dotenv from "dotenv";
import { defineConfig } from "@prisma/config"; // Menggunakan @prisma/config

dotenv.config();

export default defineConfig({
  // earlyAccess: true,
  schema: path.join("prisma", "schema.prisma"),
  // Menggunakan konfigurasi datasource standar Prisma v7
  datasource: {
    url: process.env.DATABASE_URL,
  },
});