-- CreateEnum
CREATE TYPE "WalletProvider" AS ENUM ('mpesa', 'tigopesa', 'airtelmoney', 'halopesa', 'azampesa', 'ezypesa');

-- AlterTable
ALTER TABLE "order" ADD COLUMN     "walletProvider" "WalletProvider";
