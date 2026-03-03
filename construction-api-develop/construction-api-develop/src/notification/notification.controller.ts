import { Controller, Get, Post, Body, Query, Patch, UseGuards, Req } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiResponse, ApiBody } from '@nestjs/swagger';
import { NotificationService } from './notification.service';
import { ApiTags } from '@nestjs/swagger';
@ApiTags('notifications')
@Controller('notifications')
export class NotificationController {
  constructor(private readonly notificationService: NotificationService) { }

  @Get('count')
  async getNotificationCount(@Query('userId') userId: number) {
    return await this.notificationService.getNotificationCountByUserId(userId);
  }



  @Patch('mark-read')
  async markNotificationsAsRead(
    @Query('userId') userId: number,
  ): Promise<any> {
    try {
      if (!userId) {
        return { success: false, message: 'User ID is required' };
      }
      await this.notificationService.markNotificationsAsRead(userId);
      return { success: true, message: 'Notifications marked as read successfully' };
    } catch (error) {
      console.error('Error marking notifications as read:', error);
      return { success: false, message: error.message || 'Failed to mark notifications as read' };
    }
  }

  @Patch('mark-all-read')
  async markAllNotificationsAsRead(
    @Query('userId') userId: number,
  ): Promise<any> {
    try {
      if (!userId) {
        return { success: false, message: 'User ID is required' };
      }
      await this.notificationService.markNotificationsAsRead(userId);
      return { success: true, message: 'All notifications marked as read successfully' };
    } catch (error) {
      console.error('Error marking all notifications as read:', error);
      return { success: false, message: error.message || 'Failed to mark all notifications as read' };
    }
  }

  @Get('all')
  async getAllNotifications(@Query('userId') userId: number) {
    return await this.notificationService.getAllNotificationsByUserId(userId);
  }

}
