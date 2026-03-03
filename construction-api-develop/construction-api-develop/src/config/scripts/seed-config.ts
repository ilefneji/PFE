import { PrismaClient } from '@prisma/client';

// Define a type for the Prisma client with the Config model
type PrismaClientWithConfig = PrismaClient & {
  config: {
    findFirst: () => Promise<any>;
    create: (args: { data: any }) => Promise<any>;
  };
};

async function seedConfig() {
  // Use type assertion to handle the Config model
  const prisma = new PrismaClient() as unknown as PrismaClientWithConfig;
  
  try {
    // Check if config already exists
    const existingConfig = await prisma.config.findFirst();
    
    if (!existingConfig) {
      // Create default config if none exists
      const config = await prisma.config.create({
        data: {
          priceSubscription: 10, // Default price subscription value
        },
      });
      
      console.log('Default config created:', config);
    } else {
      console.log('Config already exists:', existingConfig);
    }
  } catch (error) {
    console.error('Error seeding config:', error);
  } finally {
    await prisma.$disconnect();
  }
}

seedConfig();
