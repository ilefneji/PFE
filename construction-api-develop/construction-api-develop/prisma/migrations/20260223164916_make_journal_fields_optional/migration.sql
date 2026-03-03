/*
  Warnings:

  - You are about to drop the column `organismeType` on the `Project` table. All the data in the column will be lost.

*/
-- AlterTable
ALTER TABLE "JournalChantier" ALTER COLUMN "meteo" DROP NOT NULL;

-- AlterTable
ALTER TABLE "Project" DROP COLUMN "organismeType";

-- DropEnum
DROP TYPE "OrganismeType";
