-- CreateEnum
CREATE TYPE "OrganismeType" AS ENUM ('BUREAU_CONTROLE', 'ENTREPRISE', 'HSE', 'MAITRE_OUVRAGE');

-- AlterTable
ALTER TABLE "JournalChantier" ADD COLUMN     "sentAt" TIMESTAMP(3);

-- AlterTable
ALTER TABLE "Project" ADD COLUMN     "organismeType" "OrganismeType";
