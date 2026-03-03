import { Injectable } from '@nestjs/common';
import { CreateUserProjectPermissionDto } from './dto/create-user-project-permission.dto';
import { UpdateUserProjectPermissionDto } from './dto/update-user-project-permission.dto';
import { PrismaService } from '../prisma/prisma.service';
@Injectable()
export class UserProjectPermissionsService {
  constructor(private prisma: PrismaService) {}

  async create(createUserProjectPermissionDto: CreateUserProjectPermissionDto) {
    try {
      const newUserProjectPermission = await this.prisma.prismaClient.userProjectPermission.create({data: createUserProjectPermissionDto});
      return newUserProjectPermission.id;
    } catch (error) {
      throw new Error(error.message || "Failed to Create User Project Permission");
    }
  }

  async findAll() {
    try {
      const userProjectPermissions = await this.prisma.prismaClient.userProjectPermission.findMany();
      return userProjectPermissions;
    } catch (error) {
      throw new Error(error.message || "Failed to Find All User Project Permissions");
    }
  }

  async findOne(id: number) {
    try {
      const userProjectPermission = await this.prisma.prismaClient.userProjectPermission.findFirst({ where: { id } });
      if(userProjectPermission) {
        return userProjectPermission;
      } else {
        throw new Error(`Failed to Find User Project Permission ${id}`);
      }
    } catch (error) {
      throw new Error(error.message || `Failed to Find User Project Permission ${id}`);
    }
  }

  async update(id: number, updateUserProjectPermissionDto: UpdateUserProjectPermissionDto) {
    try {
      const userProjectPermission = await this.prisma.prismaClient.userProjectPermission.update({ where: { id }, data: updateUserProjectPermissionDto});
      return userProjectPermission.id;
    } catch (error) {
      throw new Error(error.message || `Failed to Update User Project Permission ${id}`);
    }
  }

  async remove(id: number) {
    try {
      await this.prisma.prismaClient.userProjectPermission.delete({ where: { id }});
      return id;
    } catch (error) {
      throw new Error(error.message || `Failed to Delete User Project Permission ${id}`);
    }
  }
}
