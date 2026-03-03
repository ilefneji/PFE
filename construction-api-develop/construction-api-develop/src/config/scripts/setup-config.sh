#!/bin/bash

# Run Prisma migrations to create the Config table
echo "Running Prisma migrations..."
npx prisma migrate dev

# Generate Prisma client with the new Config model
echo "Generating Prisma client..."
npx prisma generate

# Seed the default config record
echo "Seeding default config record..."
npx ts-node src/config/scripts/seed-config.ts

echo "Setup complete!"
