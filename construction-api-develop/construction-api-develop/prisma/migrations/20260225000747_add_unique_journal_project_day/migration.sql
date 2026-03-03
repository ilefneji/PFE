/*
  Warnings:

  - A unique constraint covering the columns `[projectId,jour,mois,annee]` on the table `JournalChantier` will be added. If there are existing duplicate values, this will fail.

*/
-- CreateIndex
CREATE UNIQUE INDEX "JournalChantier_projectId_jour_mois_annee_key" ON "JournalChantier"("projectId", "jour", "mois", "annee");
