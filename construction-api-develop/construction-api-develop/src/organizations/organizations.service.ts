import { Injectable } from '@nestjs/common';
import { CreateOrganizationDto } from './dto/create-organization.dto';
import { UpdateOrganizationDto } from './dto/update-organization.dto';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class OrganizationsService {
  constructor(private prisma: PrismaService) {}

  async create(createOrganizationDto: CreateOrganizationDto) {
    try {
      const organization = await this.prisma.prismaClient.organization.create({
        data: createOrganizationDto
      });
      return organization;
    } catch (error) {
      throw new Error(error.message || `Failed to Create Organization`);
    }
  }

  async findAll() {
    try {
      const organizations = await this.prisma.prismaClient.organization.findMany({
        select: {
          id: true,
          name: true,
          createdAt: true,
        }
      });
      return organizations;
    } catch (error) {
      throw new Error(error.message || `Failed to Find All Organizations`);
    }
  }

  async findOne(id: number) {
    try {
      const organization = await this.prisma.prismaClient.organization.findFirst({ where: { id }});
      if(organization) {
        return organization;
      } else {
        throw new Error(`Failed to Find organization ${id}`);
      }
    } catch (error) {
      throw new Error(error.message || `Failed to Find organization ${id}`);
    }
  }

  async update(id: number, updateOrganizationDto: UpdateOrganizationDto) {
    try {
      const organization = await this.prisma.prismaClient.organization.update({ where: { id }, data: updateOrganizationDto});
      return organization.id;
    } catch (error) {
      throw new Error(error.message || `Failed to Update Organization ${id}`);
    }
  }

  async remove(id: number) {
    try {
      await this.prisma.prismaClient.organization.delete({ where: { id }});
      return id;
    } catch (error) {
      throw new Error(error.message || `Failed to delete Organization ${id}`);
    }
  }


  async getTotalCounts() {
    try {
      const [organizationCount, userCount, projectCount, subscriptions] = await Promise.all([
        this.prisma.prismaClient.organization.count(),
        this.prisma.prismaClient.user.count(),
        this.prisma.prismaClient.project.count(),
        this.prisma.prismaClient.subscription.findMany()
      ]);

      // Calculate total revenue from paid subscriptions only
      const totalRevenue = subscriptions
        .filter(subscription => subscription.status === 'paid')
        .reduce((sum, subscription) => {
          return sum + (subscription.priceTotal || 0);
        }, 0);

      return {
        organizationCount,
        userCount,
        projectCount,
        totalRevenue
      };
    } catch (error) {
      throw new Error(error.message || 'Failed to get total counts');
    }
  }
}
