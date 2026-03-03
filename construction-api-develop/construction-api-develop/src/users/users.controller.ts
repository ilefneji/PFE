import { Body, Controller, HttpException, HttpStatus, Post, Get, Req, Res, Patch, Param, Put, Delete } from '@nestjs/common';
import { UsersService } from './users.service';
import { CreateUserDto } from './dto/create-user.dto';
import { UpdateUserDto } from './dto/update-user.dto';
import { LoginUserDto } from './dto/login-user.dto';
import { ForgotPasswordDto } from './dto/forgot-password.dto';
import { ResetPasswordDto } from './dto/reset-password.dto';
import { ValidateActivationDto } from './dto/validate-activation.dto';
import { ApiBearerAuth, ApiOperation, ApiResponse, ApiTags } from '@nestjs/swagger';
import { ValidateResetCodeDto } from './dto/validate-reset.dto';
import { SendVerificationCodeDto } from './dto/sendVerificationCode.dto';
import { UpdateUserImageDto } from './dto/update-image.dto';
import { ChangePasswordDto } from './dto/change-password.dto';
import { InviteUserDto } from './dto/invite-user.dto';
import { SocialProvider } from './dto/social-auth.dto';
import { GoogleAuthDto } from './dto/google-auth.dto';
import { MicrosoftAuthDto } from './dto/microsoft-auth.dto';
import { AppleAuthDto } from './dto/apple-auth.dto';
import { UpdateDeviceTokenDto } from './dto/update-device-token.dto';
import { ResendActivationDto } from './dto/resend-activation.dto';

@ApiTags('Users')
@Controller('users')
export class UsersController {
  constructor(private readonly usersService: UsersService) { }

  @Post('register')
  async register(@Body() createUserDto: CreateUserDto) {
    try {
      const result = await this.usersService.createUser(createUserDto);
      return result;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.UNAUTHORIZED);
    }
  }
  @Post('login')
  async login(@Body() loginUserDto: LoginUserDto) {
    try {
      const result = await this.usersService.login(loginUserDto);
      return result;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
  @Post('forgot-password')
  async forgotPassword(@Body() forgotPasswordDto: ForgotPasswordDto) {
    try {
      const result = await this.usersService.sendResetPasswordEmail(forgotPasswordDto.email);
      return result;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.UNAUTHORIZED);
    }
  }

  @Post('reset-password')
  async resetPassword(@Body() resetPasswordDto: ResetPasswordDto) {
    try {
      const result = await this.usersService.resetPassword(resetPasswordDto.email, resetPasswordDto.resetCode, resetPasswordDto.newPassword);
      return result;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.UNAUTHORIZED);
    }
  }
  @Get('get-me')
  @ApiBearerAuth('access-token')
  async getme(@Req() req) {
    try {
      const user = await this.usersService.findOneById(req['userId']);
      return user;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.UNAUTHORIZED);
    }
  }
  @Post('change-password')
  @ApiBearerAuth('access-token')
  async changePassword(@Body() changePasswordDto: ChangePasswordDto,) {
    try {

      const response = await this.usersService.changePassword(changePasswordDto);
      return response; // Retourne le message de succès
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST); // Gérer les erreurs
    }
  }
  @Post('invite')
  async inviteUser(@Body() inviteUserDto: InviteUserDto) {
    try {
      const result = await this.usersService.inviteUser(inviteUserDto);
      return result;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
  @Get()
  @ApiBearerAuth('access-token')
  async findAll(@Req() req, @Res() res) {
    try {
      const roles = await this.usersService.findAll(req['userId']);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: roles });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
  @Post('send-activation-code')
  async sendActivationCode(@Body() data: SendVerificationCodeDto) {
    try {
      const result = await this.usersService.sendActivationCode(data);
      return result;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
  
  @Post('resend-activation-code')
  @ApiOperation({ summary: 'Resend activation code to an existing user' })
  @ApiResponse({ 
    status: 200, 
    description: 'Activation code resent successfully',
    schema: {
      example: {
        statusCode: 200,
        message: 'Activation code resent successfully'
      }
    }
  })
  @ApiResponse({ status: 400, description: 'Bad Request' })
  async resendActivationCode(@Body() data: ResendActivationDto) {
    try {
      const result = await this.usersService.resendActivationCode(data.email);
      return result;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
  @Post('validate-reset-code')
  async validateRestCode(@Body() data: ValidateResetCodeDto) {
    try {
      const user = await this.usersService.validateResetCode(data);
      return user;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
  @Post('update-image')
  async updateUserImage(@Body() data: UpdateUserImageDto) {
    try {
      const updatedUser = await this.usersService.updateUserImage(data);
      return updatedUser;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
  @Post('validate-activation-code')
  async validateActivationCode(@Body() data: ValidateActivationDto) {
    try {
      const user = await this.usersService.validateActivationCode(data);
      return user;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
  @Patch('update-user')
  @ApiBearerAuth('access-token')
  async updateUser(@Body() data: UpdateUserDto, @Req() req) {
    try {
      const user = await this.usersService.updateUser(req['userId'], data);
      return user;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.UNAUTHORIZED);
    }
  }
  @Post('deactivate/:id')
  @ApiBearerAuth('access-token')
  async desactivateUser(@Param('id') id: string) {
    try {
      const userId = parseInt(id, 10);
      const response = await this.usersService.deactivateUser(userId);
      return response;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.UNAUTHORIZED);
    }
  }
  @Post('reactivate/:id')
  @ApiBearerAuth('access-token')
  async reactivateUser(@Param('id') id: string) {
    try {
      const userId = parseInt(id, 10);
      const response = await this.usersService.reactivateUser(userId);
      return response;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.UNAUTHORIZED);
    }
  }

  @Post('reactivate-admin-user/:id')
  @ApiBearerAuth('access-token')
  async reactivateAdminUser(@Param('id') id: string) {
    try {
      const userId = parseInt(id, 10);
      const response = await this.usersService.reactivateAdminUser(userId);
      return response;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.UNAUTHORIZED);
    }
  }
  
  @Post('deactivate-admin-user/:id')
  @ApiBearerAuth('access-token')
  async deactivateAdminUser(@Param('id') id: string) {
    try {
      const userId = parseInt(id, 10);
      const response = await this.usersService.deactivateAdminUser(userId);
      return response;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.UNAUTHORIZED);
    }
  }

  @Post('make-admin/:id')
  @ApiBearerAuth('access-token')
  @ApiOperation({ summary: 'Grant admin privileges to a user' })
  @ApiResponse({ 
    status: 200, 
    description: 'Admin privileges granted successfully',
    schema: {
      example: {
        statusCode: 200,
        message: 'Droits administrateur accordés avec succès',
        data: {
          id: 1,
          email: 'user@example.com',
          firstname: 'John',
          lastname: 'Doe',
          isAdmin: true
        }
      }
    }
  })
  @ApiResponse({ status: 400, description: 'Bad Request - User not found or already admin' })
  @ApiResponse({ status: 401, description: 'Unauthorized' })
  async makeAdmin(@Param('id') id: string) {
    try {
      const userId = parseInt(id, 10);
      const response = await this.usersService.makeAdmin(userId);
      return response;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
  
  @Delete(':id')
  @ApiBearerAuth('access-token')
  @ApiOperation({ summary: 'Delete a user permanently' })
  @ApiResponse({ 
    status: 200, 
    description: 'User has been permanently deleted',
    schema: {
      example: {
        statusCode: 200,
        message: 'User has been permanently deleted'
      }
    }
  })
  @ApiResponse({ status: 400, description: 'Bad Request' })
  @ApiResponse({ status: 401, description: 'Unauthorized' })
  async deleteUser(@Param('id') id: string) {
    try {
      const userId = parseInt(id, 10);
      const response = await this.usersService.deleteUser(userId);
      return response;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get(':id')
  @ApiBearerAuth('access-token')
  @ApiOperation({ summary: 'Get user by ID' })
  @ApiResponse({ 
    status: 200, 
    description: 'Returns the user with the specified ID',
    schema: {
      example: {
        statusCode: 200,
        user: {
          id: 1,
          email: 'user@example.com',
          firstname: 'John',
          lastname: 'Doe',
          isActive: true,
          isConfirmed: true
        }
      }
    }
  })
  @ApiResponse({ status: 400, description: 'Bad Request' })
  @ApiResponse({ status: 401, description: 'Unauthorized' })
  async getUserById(@Param('id') id: string) {
    try {
      const userId = parseInt(id, 10);
      const result = await this.usersService.findOneById(userId);
      return result;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Patch('update-device-token')
  @ApiBearerAuth('access-token')
  @ApiOperation({ summary: 'Update device token for push notifications' })
  @ApiResponse({ 
    status: 200, 
    description: 'Device token updated successfully',
    schema: {
      example: {
        statusCode: 200,
        message: 'Device token updated successfully',
        data: {
          id: 1,
          email: 'user@example.com',
          deviceToken: 'device_token_here'
        }
      }
    }
  })
  @ApiResponse({ status: 400, description: 'Bad Request' })
  @ApiResponse({ status: 401, description: 'Unauthorized' })
  async updateDeviceToken(@Body() updateDeviceTokenDto: UpdateDeviceTokenDto, @Req() req) {
    try {
      const result = await this.usersService.updateDeviceToken(updateDeviceTokenDto.idUser, updateDeviceTokenDto.deviceToken);
      return result;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }


  // Google Authentication
  @Post('google/login')
  @ApiOperation({ summary: 'Login with Google' })
  @ApiResponse({ 
    status: 200, 
    description: 'Successfully logged in with Google',
    schema: {
      example: {
        user: {
          id: 1,
          email: 'user@example.com',
          firstname: 'John',
          lastname: 'Doe',
          isActive: true,
          isConfirmed: true
        },
        token: 'jwt_token_here'
      }
    }
  })
  @ApiResponse({ status: 400, description: 'Bad Request' })
  async googleLogin(@Body() body: GoogleAuthDto) {
    try {
      const result = await this.usersService.socialAuth({
        token: body.token,
        provider: SocialProvider.GOOGLE
      }, true);
      return result;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Post('google/register')
  @ApiOperation({ summary: 'Register with Google' })
  @ApiResponse({ 
    status: 200, 
    description: 'Successfully registered with Google',
    schema: {
      example: {
        user: {
          id: 1,
          email: 'user@example.com',
          firstname: 'John',
          lastname: 'Doe',
          isActive: true,
          isConfirmed: true
        },
        token: 'jwt_token_here'
      }
    }
  })
  @ApiResponse({ status: 400, description: 'Bad Request' })
  async googleRegister(@Body() body: GoogleAuthDto) {
    try {
      const result = await this.usersService.socialAuth({
        token: body.token,
        provider: SocialProvider.GOOGLE
      }, false);
      return result;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  // Microsoft Authentication
  @Post('microsoft/login')
  @ApiOperation({ summary: 'Login with Microsoft' })
  @ApiResponse({ 
    status: 200, 
    description: 'Successfully logged in with Microsoft',
    schema: {
      example: {
        user: {
          id: 1,
          email: 'user@example.com',
          firstname: 'John',
          lastname: 'Doe',
          isActive: true,
          isConfirmed: true
        },
        token: 'jwt_token_here'
      }
    }
  })
  @ApiResponse({ status: 400, description: 'Bad Request' })
  async microsoftLogin(@Body() body: MicrosoftAuthDto) {
    try {
      const result = await this.usersService.socialAuth({
        token: body.token,
        provider: SocialProvider.MICROSOFT
      }, true);
      return result;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Post('microsoft/register')
  @ApiOperation({ summary: 'Register with Microsoft' })
  @ApiResponse({ 
    status: 200, 
    description: 'Successfully registered with Microsoft',
    schema: {
      example: {
        user: {
          id: 1,
          email: 'user@example.com',
          firstname: 'John',
          lastname: 'Doe',
          isActive: true,
          isConfirmed: true
        },
        token: 'jwt_token_here'
      }
    }
  })
  @ApiResponse({ status: 400, description: 'Bad Request' })
  async microsoftRegister(@Body() body: MicrosoftAuthDto) {
    try {
      const result = await this.usersService.socialAuth({
        token: body.token,
        provider: SocialProvider.MICROSOFT
      }, false);
      return result;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  // Apple Authentication
  @Post('apple/login')
  @ApiOperation({ summary: 'Login with Apple' })
  @ApiResponse({ 
    status: 200, 
    description: 'Successfully logged in with Apple',
    schema: {
      example: {
        user: {
          id: 1,
          email: 'user@example.com',
          firstname: 'John',
          lastname: 'Doe',
          isActive: true,
          isConfirmed: true
        },
        token: 'jwt_token_here'
      }
    }
  })
  @ApiResponse({ status: 400, description: 'Bad Request' })
  async appleLogin(@Body() body: AppleAuthDto) {
    try {
      const result = await this.usersService.socialAuth({
        token: body.token,
        provider: SocialProvider.APPLE
      }, true);
      return result;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Post('apple/register')
  @ApiOperation({ summary: 'Register with Apple' })
  @ApiResponse({ 
    status: 200, 
    description: 'Successfully registered with Apple',
    schema: {
      example: {
        user: {
          id: 1,
          email: 'user@example.com',
          firstname: 'John',
          lastname: 'Doe',
          isActive: true,
          isConfirmed: true
        },
        token: 'jwt_token_here'
      }
    }
  })
  @ApiResponse({ status: 400, description: 'Bad Request' })
  async appleRegister(@Body() body: AppleAuthDto) {
    try {
      const result = await this.usersService.socialAuth({
        token: body.token,
        provider: SocialProvider.APPLE
      }, false);
      return result;
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
}