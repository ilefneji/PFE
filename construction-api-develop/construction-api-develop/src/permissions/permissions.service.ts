import { Injectable } from '@nestjs/common';
import { CreatePermissionDto } from './dto/create-permission.dto';
import { UpdatePermissionDto } from './dto/update-permission.dto';
import { PrismaService } from '../prisma/prisma.service';
@Injectable()
export class PermissionsService {
  constructor(private prisma: PrismaService) {}

  async create(createPermissionDto: CreatePermissionDto) {
    try {
      const permission = await this.prisma.prismaClient.permission.create({data: createPermissionDto});
      return permission.id;
    } catch (error) {
      throw new Error(error.message || `Failed to Create Permission`);
    }
  }

  async findAll() {
    try {
      const permissions = await this.prisma.prismaClient.permission.findMany();
      return permissions
    } catch (error) {
      throw new Error(error.message || `Failed to Find All Permissions`);
    }
  }

  async findOne(id: number) {
    try {
      const permission = await this.prisma.prismaClient.permission.findFirst({ where: { id } });
      if(permission) {
        return permission;
      } else {
        throw new Error(`Failed to Find Permission ${id}`);
      }
    } catch (error) {
      throw new Error(error.message || `Failed to Find Permission ${id}`);
    }
  }

  async update(id: number, updatePermissionDto: UpdatePermissionDto) {
    try {
      const permission = await this.prisma.prismaClient.permission.update({ where: { id }, data: updatePermissionDto});
      return permission.id;
    } catch (error) {
      throw new Error(error.message || `Failed to Update Permission ${id}`);
    }
  }

  async remove(id: number) {
    try {
      await this.prisma.prismaClient.permission.delete({ where: { id }});
      return id;
    } catch (error) {
      throw new Error(error.message || `Failed to delete Permission ${id}`);
    }
  }
}
