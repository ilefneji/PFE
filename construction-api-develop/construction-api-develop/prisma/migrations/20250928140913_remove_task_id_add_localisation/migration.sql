/*
  Warnings:

  - You are about to drop the column `taskId` on the `Reserve` table. All the data in the column will be lost.
  - Added the required column `localisation` to the `Reserve` table without a default value. This is not possible if the table is not empty.

*/
-- AlterTable
ALTER TABLE "Reserve" DROP COLUMN "taskId",
ADD COLUMN     "localisation" TEXT NOT NULL;
