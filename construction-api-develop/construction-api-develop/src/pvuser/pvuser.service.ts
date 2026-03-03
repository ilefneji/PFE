import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { AddPVUserDto } from './dto/create-pvuser.dto';
import { UpdatePVUserDto } from './dto/update-pvuser.dto';


@Injectable()
export class PVUserService {
  constructor(private readonly prisma: PrismaService) {}

  // Add a user to a PV
  async addUserToPV(dto: AddPVUserDto) {
    const { pvId, userId, approved } = dto;

    // Ensure PV and User exist
    const pv = await this.prisma.prismaClient.pV.findUnique({ where: { id: pvId } });
    if (!pv) throw new NotFoundException(`PV with ID ${pvId} not found`);

    const user = await this.prisma.prismaClient.user.findUnique({ where: { id: userId } });
    if (!user) throw new NotFoundException(`User with ID ${userId} not found`);

    return this.prisma.prismaClient.pVUser.create({
      data: {
        pvId,
        userId,
        approved,
      },
    });
  }

  // Get all PVUsers
  async getAllPVUsers() {
    return this.prisma.prismaClient.pVUser.findMany({
      include: {
        pv: true,
        user: true,
      },
    });
  }

  // Get a specific PVUser by ID
  async getPVUserById(id: number) {
    const pvUser = await this.prisma.prismaClient.pVUser.findUnique({
      where: { id },
      include: {
        pv: true,
        user: true,
      },
    });

    if (!pvUser) throw new NotFoundException(`PVUser with ID ${id} not found`);
    return pvUser;
  }

  // Update approval status for a PVUser
  async updateApproval(id: number, dto: UpdatePVUserDto) {
    const { approved } = dto;

    const pvUser = await this.prisma.prismaClient.pVUser.findUnique({ where: { id } });
    if (!pvUser) throw new NotFoundException(`PVUser with ID ${id} not found`);

    return this.prisma.prismaClient.pVUser.update({
      where: { id },
      data: { approved },
    });
  }

  // Delete a PVUser
  async deletePVUser(id: number) {
    const pvUser = await this.prisma.prismaClient.pVUser.findUnique({ where: { id } });
    if (!pvUser) throw new NotFoundException(`PVUser with ID ${id} not found`);

    return this.prisma.prismaClient.pVUser.delete({ where: { id } });
  }
}
