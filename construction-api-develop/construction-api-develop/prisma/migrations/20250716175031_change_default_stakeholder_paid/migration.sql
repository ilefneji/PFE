-- AlterTable
ALTER TABLE "Project" ALTER COLUMN "stakeholderPaid" DROP NOT NULL,
ALTER COLUMN "stakeholderPaid" SET DEFAULT 1;
