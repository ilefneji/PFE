import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateCommentDto } from './dto/create-comment.dto';
import { UpdateCommentDto } from './dto/update-comment.dto';

@Injectable()
export class CommentService {
  constructor(private prisma: PrismaService) {}

  async create(createCommentDto: CreateCommentDto) {
    // Check if the pVComment exists
    const pvComment = await this.prisma.prismaClient.pVComment.findUnique({
      where: { id: createCommentDto.pvCommentId },
    });

    if (!pvComment) {
      throw new NotFoundException(
        `pVComment with ID ${createCommentDto.pvCommentId} not found`,
      );
    }

    return this.prisma.prismaClient.comment.create({
      data: {
        content: createCommentDto.content,
        userId: createCommentDto.userId,
        pvCommentId: createCommentDto.pvCommentId,
        fileId: createCommentDto.fileId,
      },
    });
  }

  findAll() {
    return this.prisma.prismaClient.comment.findMany();
  }

  async findOne(id: number) {
    const comment = await this.prisma.prismaClient.comment.findUnique({
      where: { id },
    });

    if (!comment) {
      throw new NotFoundException(`Comment with ID ${id} not found`);
    }

    return comment;
  }

  async findByPvCommentId(pvCommentId: number) {
    const pvComment = await this.prisma.prismaClient.pVComment.findUnique({
      where: { id: pvCommentId },
    });

    if (!pvComment) {
      throw new NotFoundException(`pVComment with ID ${pvCommentId} not found`);
    }

    return this.prisma.prismaClient.comment.findMany({
      where: { pvCommentId },
      orderBy: { dateCreated: 'desc' },
    });
  }

  async update(id: number, updateCommentDto: UpdateCommentDto) {
    const comment = await this.prisma.prismaClient.comment.findUnique({
      where: { id },
    });

    if (!comment) {
      throw new NotFoundException(`Comment with ID ${id} not found`);
    }

    return this.prisma.prismaClient.comment.update({
      where: { id },
      data: updateCommentDto,
    });
  }

  async remove(id: number) {
    const comment = await this.prisma.prismaClient.comment.findUnique({
      where: { id },
    });

    if (!comment) {
      throw new NotFoundException(`Comment with ID ${id} not found`);
    }

    return this.prisma.prismaClient.comment.delete({
      where: { id },
    });
  }
}
