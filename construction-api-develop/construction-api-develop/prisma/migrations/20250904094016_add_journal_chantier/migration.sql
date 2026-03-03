-- CreateTable
CREATE TABLE "JournalChantier" (
    "id" TEXT NOT NULL,
    "projectId" INTEGER NOT NULL,
    "userId" INTEGER NOT NULL,
    "jour" INTEGER NOT NULL,
    "mois" INTEGER NOT NULL,
    "annee" INTEGER NOT NULL,
    "meteo" TEXT NOT NULL,
    "accidents" TEXT,
    "materiaux" TEXT,
    "essaisControle" TEXT,
    "experience" TEXT,
    "observations" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "JournalChantier_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "JournalHistory" (
    "id" TEXT NOT NULL,
    "journalId" TEXT NOT NULL,
    "userId" INTEGER NOT NULL,
    "action" TEXT NOT NULL,
    "changes" JSONB NOT NULL,
    "timestamp" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "JournalHistory_pkey" PRIMARY KEY ("id")
);

-- AddForeignKey
ALTER TABLE "JournalChantier" ADD CONSTRAINT "JournalChantier_projectId_fkey" FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "JournalChantier" ADD CONSTRAINT "JournalChantier_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "JournalHistory" ADD CONSTRAINT "JournalHistory_journalId_fkey" FOREIGN KEY ("journalId") REFERENCES "JournalChantier"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "JournalHistory" ADD CONSTRAINT "JournalHistory_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
