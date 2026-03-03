/*
  Warnings:

  - You are about to drop the column `imageId` on the `Project` table. All the data in the column will be lost.

*/
-- DropForeignKey
ALTER TABLE "Project" DROP CONSTRAINT "Project_imageId_fkey";

-- AlterTable
ALTER TABLE "Project" DROP COLUMN "imageId";
