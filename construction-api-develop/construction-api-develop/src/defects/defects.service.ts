import { Injectable  } from '@nestjs/common';
import { CreateDefectDto } from './dto/create-defect.dto';
import { UpdateDefectDto } from './dto/update-defect.dto';
import { PrismaService } from '../prisma/prisma.service';
@Injectable()
export class DefectsService {
  constructor(private prisma: PrismaService) { }

  async create(createDefectDto: CreateDefectDto, userId: number) {
    try {
      const { eventId, listIdFiles, listIdActivities, listIdUsers, ...defectData } = createDefectDto;
      const defect = await this.prisma.prismaClient.defect.create({ data: { ...defectData } });

      const activityDefectData = listIdActivities.map(el => ({
        activityId: el,
        defectId: defect.id
      }))

      if(activityDefectData?.length) {
        const activityDefect = await this.prisma.prismaClient.defectActivity.createMany({ data: activityDefectData });
      }

      const userDefectData = listIdUsers.map(el => ({
        userId: el,
        defectId: defect.id
      }))

      if(userDefectData?.length) {
        const userDefect = await this.prisma.prismaClient.defectUser.createMany({ data: userDefectData });
      }
      
      const fileDefectData = listIdUsers.map(el => ({
        fileId: el,
        defectId: defect.id
      }))

      if(userDefectData?.length) {
        const fileDefect = await this.prisma.prismaClient.defectFile.createMany({ data: fileDefectData });
      }
      return defect.id;
    } catch (error) {
      throw new Error(error.message || "Failed to Create Defect");
    }
  }

  async findAll(userId: number, projectId: number) {
    try {
      const defects = await this.prisma.prismaClient.defect.findMany();
      return defects;
    } catch (error) {
      throw new Error(error.message || "Failed to Find All Defects");
    }
  }

  async findOne(id: number) {
    try {
      const defect = await this.prisma.prismaClient.defect.findFirst({
        where: { id },
      });
      if (defect) {
        return defect;
      } else {
        throw new Error(`Failed to Find Defect ${id}`);
      }
    } catch (error) {
      throw new Error(error.message || `Failed to Find Defect ${id}`);
    }
  }

  async update(id: number, updateDefectDto: UpdateDefectDto) {
    try {
      const { eventId, listIdFiles, listIdActivities, listIdUsers, ...defectData } = updateDefectDto;

      const defect = await this.prisma.prismaClient.defect.update({ where: { id }, data: { ...defectData } });
      
      if(listIdActivities?.length) {
        const activityDefectData = listIdActivities.map(el => ({
          activityId: el,
          defectId: defect.id
        }))
        const activityDefect = await this.prisma.prismaClient.defectActivity.createMany({ data: activityDefectData });
      }

      if(listIdUsers?.length) {
        const userDefectData = listIdUsers.map(el => ({
          userId: el,
          defectId: defect.id
        }))
        const userDefect = await this.prisma.prismaClient.defectUser.createMany({ data: userDefectData });
      }
      if(listIdUsers?.length) {
        const fileDefectData = listIdUsers.map(el => ({
          fileId: el,
          defectId: defect.id
        }))
        const fileDefect = await this.prisma.prismaClient.defectFile.createMany({ data: fileDefectData });
      }

      return defect.id;
    } catch (error) {
      throw new Error(error.message || `Failed to Update Defect ${id}`);
    }
  }

  async remove(id: number) {
    try {
      await this.prisma.prismaClient.defectActivity.deleteMany({ where: { defectId: id } });
      await this.prisma.prismaClient.defectUser.deleteMany({ where: { defectId: id } });
      await this.prisma.prismaClient.defectFile.deleteMany({ where: { defectId: id } });
      await this.prisma.prismaClient.defect.delete({ where: { id } });
      return id;
    } catch (error) {
      throw new Error(error.message || `Failed to Delete Defect ${id}`);
    }
  }
}