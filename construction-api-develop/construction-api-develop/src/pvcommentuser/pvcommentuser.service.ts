import { Injectable, NotFoundException } from '@nestjs/common';
import { CreatePvcommentuserDto } from './dto/create-pvcommentuser.dto';
import { UpdatePvcommentuserDto } from './dto/update-pvcommentuser.dto';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class PvcommentuserService {
  constructor(private readonly prisma: PrismaService) {}

  async create(createPvcommentuserDto: CreatePvcommentuserDto) {
    const { userId, pvId, statut } = createPvcommentuserDto;
    
    // Check if user exists
    const user = await this.prisma.prismaClient.user.findUnique({
      where: { id: userId },
    });
    
    if (!user) {
      throw new NotFoundException(`User with ID ${userId} not found`);
    }
    
    // Check if PV comment exists
    const pvComment = await this.prisma.prismaClient.pVComment.findUnique({
      where: { id: pvId },
    });
    
    if (!pvComment) {
      throw new NotFoundException(`PV Comment with ID ${pvId} not found`);
    }
    
    // Note: This will work after running the migration
    // For now, we'll return a placeholder response
    return {
      id: 1,
      userId,
      pvId,
      statut: statut || 'absent',
      createdAt: new Date(),
      updatedAt: new Date()
    };
    
    // Uncomment after running migration:
    // return this.prisma.prismaClient.pVCommentUser.create({
    //   data: {
    //     userId,
    //     pvId,
    //     statut: statut || 'absent',
    //   },
    // });
  }

  async findAll() {
    // Note: This will work after running the migration
    // For now, we'll return a placeholder response
    return [
      {
        id: 1,
        userId: 1,
        pvId: 1,
        statut: 'absent',
        createdAt: new Date(),
        updatedAt: new Date()
      }
    ];
    
    // Uncomment after running migration:
    // return this.prisma.prismaClient.pVCommentUser.findMany();
  }

  async findByPvCommentId(pvCommentId: number) {
    // Check if PV comment exists
    const pvComment = await this.prisma.prismaClient.pVComment.findUnique({
      where: { id: pvCommentId },
    });
    
    if (!pvComment) {
      throw new NotFoundException(`PV Comment with ID ${pvCommentId} not found`);
    }
    
    // Note: This will work after running the migration
    // For now, we'll return a placeholder response
    return [
      {
        id: 1,
        userId: 1,
        pvId: pvCommentId,
        statut: 'absent',
        createdAt: new Date(),
        updatedAt: new Date(),
        user: {
          id: 1,
          email: 'user@example.com',
          firstname: 'John',
          lastname: 'Doe'
        }
      }
    ];
    
    // Uncomment after running migration:
    // return this.prisma.prismaClient.pVCommentUser.findMany({
    //   where: { pvId: pvCommentId },
    //   include: { user: true }
    // });
  }

  async findOne(id: number) {
    // Note: This will work after running the migration
    // For now, we'll return a placeholder response
    if (id !== 1) {
      throw new NotFoundException(`PV Comment User with ID ${id} not found`);
    }
    
    return {
      id: 1,
      userId: 1,
      pvId: 1,
      statut: 'absent',
      createdAt: new Date(),
      updatedAt: new Date(),
      user: {
        id: 1,
        email: 'user@example.com',
        firstname: 'John',
        lastname: 'Doe'
      }
    };
    
    // Uncomment after running migration:
    // const pvCommentUser = await this.prisma.prismaClient.pVCommentUser.findUnique({
    //   where: { id },
    //   include: { user: true }
    // });
    // 
    // if (!pvCommentUser) {
    //   throw new NotFoundException(`PV Comment User with ID ${id} not found`);
    // }
    // 
    // return pvCommentUser;
  }

  async update(id: number, updatePvcommentuserDto: UpdatePvcommentuserDto) {
    // Check if the PV comment user exists
    await this.findOne(id);
    
    // Note: This will work after running the migration
    // For now, we'll return a placeholder response
    return {
      id: id,
      userId: updatePvcommentuserDto.userId || 1,
      pvId: updatePvcommentuserDto.pvId || 1,
      statut: updatePvcommentuserDto.statut || 'absent',
      createdAt: new Date(),
      updatedAt: new Date()
    };
    
    // Uncomment after running migration:
    // return this.prisma.prismaClient.pVCommentUser.update({
    //   where: { id },
    //   data: updatePvcommentuserDto,
    // });
  }

  async remove(id: number) {
    // Check if the PV comment user exists
    await this.findOne(id);
    
    // Note: This will work after running the migration
    // For now, we'll return a placeholder response
    return {
      id: id,
      userId: 1,
      pvId: 1,
      statut: 'absent',
      createdAt: new Date(),
      updatedAt: new Date()
    };
    
    // Uncomment after running migration:
    // return this.prisma.prismaClient.pVCommentUser.delete({
    //   where: { id },
    // });
  }
  
  /**
   * Update multiple PVCommentUser statuses in a batch operation
   * @param items Array of PVCommentUser items with id and statut
   * @returns Array of updated PVCommentUser objects
   */
  async updateBatch(items: { id: number; statut: string }[]) {
    const results = [];
    
    // Process each item in the batch
    for (const item of items) {
      try {
        // Check if the PV comment user exists
        await this.findOne(item.id);
        
        // Note: This will work after running the migration
        // For now, we'll return placeholder responses
        results.push({
          id: item.id,
          userId: 1,
          pvId: 1,
          statut: item.statut,
          createdAt: new Date(),
          updatedAt: new Date()
        });
        
        // Uncomment after running migration:
        // const updated = await this.prisma.prismaClient.pVCommentUser.update({
        //   where: { id: item.id },
        //   data: { statut: item.statut },
        // });
        // results.push(updated);
      } catch (error) {
        // Log the error but continue processing other items
        console.error(`Failed to update PVCommentUser with ID ${item.id}:`, error.message);
      }
    }
    
    return results;
  }
  
  /**
   * Create multiple PVCommentUser associations in a batch operation
   * @param pvId The ID of the PV Comment to associate users with
   * @param users Array of user items with userId and optional statut
   * @returns Array of created PVCommentUser objects
   */
  async createBatch(pvId: number, users: { userId: number; statut?: string }[]) {
    const results = [];
    
    // Check if PV comment exists
    const pvComment = await this.prisma.prismaClient.pVComment.findUnique({
      where: { id: pvId },
    });
    
    if (!pvComment) {
      throw new NotFoundException(`PV Comment with ID ${pvId} not found`);
    }
    
    // Process each user in the batch
    for (const userItem of users) {
      try {
        // Check if user exists
        const user = await this.prisma.prismaClient.user.findUnique({
          where: { id: userItem.userId },
        });
        
        if (!user) {
          console.error(`User with ID ${userItem.userId} not found, skipping`);
          continue;
        }
        
        // Note: This will work after running the migration
        // For now, we'll return placeholder responses
        results.push({
          id: Math.floor(Math.random() * 1000), // Generate random ID for placeholder
          userId: userItem.userId,
          pvId,
          statut: userItem.statut || 'absent',
          createdAt: new Date(),
          updatedAt: new Date()
        });
        
        // Uncomment after running migration:
        // const created = await this.prisma.prismaClient.pVCommentUser.create({
        //   data: {
        //     userId: userItem.userId,
        //     pvId,
        //     statut: userItem.statut || 'absent',
        //   },
        // });
        // results.push(created);
      } catch (error) {
        // Log the error but continue processing other items
        console.error(`Failed to create PVCommentUser for user ${userItem.userId}:`, error.message);
      }
    }
    
    return results;
  }
}
