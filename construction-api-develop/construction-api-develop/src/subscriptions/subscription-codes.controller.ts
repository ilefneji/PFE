import { Controller, Post, Body, Get, Param, HttpStatus, Res, HttpException } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth } from '@nestjs/swagger';
import { SubscriptionCodesService } from './subscription-codes.service';
import { CreateSubscriptionCodeDto } from './dto/create-subscription-code.dto';

@ApiTags('subscription-codes')
@Controller('subscription-codes')
export class SubscriptionCodesController {
  constructor(private readonly subscriptionCodesService: SubscriptionCodesService) {}

  @Post()
  @ApiBearerAuth('access-token')
  @ApiOperation({ summary: 'Generate a subscription code for a project' })
  @ApiResponse({ status: 200, description: 'Subscription code generated successfully' })
  @ApiResponse({ status: 400, description: 'Bad request' })
  async generateCode(@Body() createSubscriptionCodeDto: CreateSubscriptionCodeDto, @Res() res) {
    try {
      const subscriptionCode = await this.subscriptionCodesService.createSubscriptionCode(
        createSubscriptionCodeDto.projectId,
        createSubscriptionCodeDto.numberOfMembers,
        createSubscriptionCodeDto.maxUses,
      );
      
      return res.status(HttpStatus.OK).json({
        statusCode: HttpStatus.OK,
        message: 'Subscription code generated successfully',
        data: subscriptionCode,
      });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get('verify/:code')
  @ApiOperation({ summary: 'Verify a subscription code' })
  @ApiResponse({ status: 200, description: 'Subscription code verified successfully' })
  @ApiResponse({ status: 400, description: 'Invalid subscription code' })
  async verifyCode(@Param('code') code: string, @Res() res) {
    try {
      const result = await this.subscriptionCodesService.validateSubscriptionCode(code);
      
      return res.status(HttpStatus.OK).json({
        statusCode: HttpStatus.OK,
        message: result.message,
        isValid: result.isValid,
        data: result.subscriptionCode,
      });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
  
  @Post('use/:code')
  @ApiOperation({ summary: 'Use a subscription code' })
  @ApiResponse({ status: 200, description: 'Subscription code used successfully' })
  @ApiResponse({ status: 400, description: 'Invalid subscription code' })
  async useCode(
    @Param('code') code: string, 
    @Body() body: { userEmail?: string },
    @Res() res
  ) {
    try {
      const result = await this.subscriptionCodesService.useSubscriptionCode(code, body?.userEmail);
      return res.status(HttpStatus.OK).json({
        statusCode: HttpStatus.OK,
        message: 'Subscription code used successfully',
        data: result,
      });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get('project/:projectId')
  @ApiBearerAuth('access-token')
  @ApiOperation({ summary: 'Get all subscription codes for a project' })
  @ApiResponse({ status: 200, description: 'Subscription codes retrieved successfully' })
  @ApiResponse({ status: 400, description: 'Bad request' })
  async getCodesByProject(@Param('projectId') projectId: string, @Res() res) {
    try {
      const subscriptionCodes = await this.subscriptionCodesService.getSubscriptionCodesByProject(
        parseInt(projectId, 10),
      );
      
      return res.status(HttpStatus.OK).json({
        statusCode: HttpStatus.OK,
        message: 'Subscription codes retrieved successfully',
        data: subscriptionCodes,
      });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
  
  @Get('stats/:projectId')
  @ApiBearerAuth('access-token')
  @ApiOperation({ summary: 'Get subscription code usage statistics for a project' })
  @ApiResponse({ status: 200, description: 'Statistics retrieved successfully' })
  @ApiResponse({ status: 400, description: 'Bad request' })
  async getCodeStats(@Param('projectId') projectId: string, @Res() res) {
    try {
      const stats = {
        totalCodes: 0,
        usedCodes: 0,
        totalMembers: 0,
        // This would be implemented in a future update
      };
      
      // Get all codes for the project
      const codes = await this.subscriptionCodesService.getSubscriptionCodesByProject(
        parseInt(projectId, 10),
      );
      
      // Calculate statistics
      stats.totalCodes = codes.length;
      stats.usedCodes = codes.filter(code => code.isUsed).length;
      stats.totalMembers = codes.reduce((sum, code) => sum + code.numberOfMembers, 0);
      
      return res.status(HttpStatus.OK).json({
        statusCode: HttpStatus.OK,
        message: 'Subscription code statistics retrieved successfully',
        data: stats,
      });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
}
