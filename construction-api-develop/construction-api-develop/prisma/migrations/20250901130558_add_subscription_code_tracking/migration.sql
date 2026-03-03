/*
  Warnings:

  - You are about to drop the column `isPaid` on the `SubscriptionCode` table. All the data in the column will be lost.
  - You are about to drop the column `paidAt` on the `SubscriptionCode` table. All the data in the column will be lost.

*/
-- AlterTable
ALTER TABLE "SubscriptionCode" DROP COLUMN "isPaid",
DROP COLUMN "paidAt",
ADD COLUMN     "remainingUses" INTEGER,
ADD COLUMN     "usedCount" INTEGER NOT NULL DEFAULT 0;
