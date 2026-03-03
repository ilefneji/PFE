import { BadRequestException, Injectable, Logger } from '@nestjs/common';
import * as bcrypt from 'bcryptjs';
import { ValidateActivationDto } from './dto/validate-activation.dto';
import { CreateUserDto } from './dto/create-user.dto';
import { UpdateUserDto } from './dto/update-user.dto';
import { PrismaService } from '../prisma/prisma.service';
import * as jwt from 'jsonwebtoken';
import { LoginUserDto } from './dto/login-user.dto';
import { v4 as uuidv4 } from 'uuid';
import { ValidateResetCodeDto } from './dto/validate-reset.dto';
import { SendVerificationCodeDto } from './dto/sendVerificationCode.dto';
import { UpdateUserImageDto } from './dto/update-image.dto';
import { ChangePasswordDto } from './dto/change-password.dto';
import { WinstonLogger } from 'src/winston-logger.config';
import { InviteUserDto } from './dto/invite-user.dto';
import { SocialAuthDto, SocialProvider } from './dto/social-auth.dto';
import axios from 'axios';
import { MailService } from '../mail/mail.service';

@Injectable()
export class UsersService {
  logger = new WinstonLogger();

  constructor(private prisma: PrismaService, private readonly mailService: MailService) { }

  generateRandomPassword(length) {
    const charset = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#$%^&*()_-+=<>?";
    let password = "";
    for (let i = 0; i < length; i++) {
      const randomIndex = Math.floor(Math.random() * charset.length);
      password += charset[randomIndex];
    }
    return password;
  }

  generateActivationCode() {
    const min = 1000;
    const max = 9999;
    return Math.floor(Math.random() * (max - min + 1)) + min;
  }

  async createUser(data: CreateUserDto) {
    try {
      const { userProjectPermissions, ...userData } = data;

      const existingUser = await this.prisma.prismaClient.user.findUnique({ where: { email: data.email } });
      if (existingUser) {
        throw new Error('Email already exists');
      }
      if (!userData.password) {
        userData.password = this.generateRandomPassword(8);
      }
      const hashedPassword = await bcrypt.hash(userData.password, 10);
      let user = await this.prisma.prismaClient.user.create({
        data: {
          firstname: userData.firstname,
          lastname: userData.lastname,
          function: userData.function,
          email: userData.email,
          imageId: userData.imageId,
          phone: userData.phone,
          password: hashedPassword,
          organizationId: userData.organizationId,
          resetToken: ""
        },
      });
      if (userProjectPermissions?.length) {
        const userProjectPermissionsData = [];
        for (let index = 0; index < userProjectPermissions.length; index++) {
          const userProjectPermission = userProjectPermissions[index];
          for (let j = 0; j < userProjectPermission.permissionSlugs.length; j++) {
            const element = userProjectPermission.permissionSlugs[j];
            userProjectPermissionsData.push({
              projectId: userProjectPermission.projectId,
              permissionSlug: element,
              userId: userProjectPermission.userId
            })
          }
        }
        const userProjectPermission = await this.prisma.prismaClient.userProjectPermission.createMany({ data: userProjectPermissionsData });
        await this.prisma.prismaClient.userProjectPermission.createMany({ data: userProjectPermissionsData });
      }
      const token = await this.generateToken(user);
      this.logger.info(`User created successfully ID : ${user.id}`);

      return { statusCode: 200, data: { user, token } };
    } catch (error) {
      this.logger.error(`Failed to registrer : ${error}`);
      throw new Error(error.message || "Failed to registrer");
    }
  }

  async validateActivationCode(data: ValidateActivationDto) {
    const { email, activationCode } = data;

    try {
      // Find the existing user by email
      const existingUser = await this.prisma.prismaClient.user.findUnique({
        where: { email },
      });

      // Check if the user exists
      if (!existingUser) {
        throw new Error('Email doesn\'t exist');
      }

      // Check if the user is already active
      if (existingUser.isActive) {
        throw new Error('User already active');
      }

      // Validate the activation code
      const isValidActivationCode = await bcrypt.compare(activationCode.toString(), existingUser.activationCode);

      // Optionally allow a hardcoded fallback activation code (for testing purposes)
      if (!isValidActivationCode) {
        throw new Error('Invalid Activation Code');
      }

      // Activate the user
      await this.prisma.prismaClient.user.update({
        where: { email },
        data: { isActive: true },
      });

      // Generate token for the user
      const token = await this.generateToken(existingUser);
      this.logger.info(`User activated successfully ID : ${existingUser.id}`);

      return {
        statusCode: 200,
        data: { user: existingUser, token }
      };

    } catch (error) {
      this.logger.error(`Failed to activate user with email: ${email} error : ${error}`);
      throw new Error(error.message || "Failed to activate your account");
    }
  }

  async sendActivationCode(data: SendVerificationCodeDto) {
    const { email, password } = data; // Only include email and password

    try {
      // Check if the user exists and is inactive
      const existingUser = await this.prisma.prismaClient.user.findUnique({
        where: { email },
      });

      // If the user does not exist, create a new one
      if (!existingUser) {
        // Validate password strength here if needed

        // Hash the provided password
        const hashedPassword = await bcrypt.hash(password, 10);

        // Create a new user
        await this.prisma.prismaClient.user.create({
          data: {
            email,
            password: hashedPassword,
            isActive: false, // Set isActive to false
          },
        });
      } else {
        // If the user exists and is already active, throw an error
        if (existingUser.isActive) {
          throw new Error('User is already active');
        }
      }

      // Generate a 4-digit activation code
      const activationCode = Math.floor(1000 + Math.random() * 9000).toString(); // Generates a number between 1000 and 9999

      // Hash the activation code
      const hashedActivationCode = await bcrypt.hash(activationCode, 10);

      // Update the user with the new activation code
      await this.prisma.prismaClient.user.update({
        where: { email },
        data: {
          activationCode: hashedActivationCode,
        },
      });

      // Use the mail service to send the activation code email
      await this.mailService.sendActivationCode(email, activationCode);
      this.logger.info(`Activation email sent successfully to: ${email}`);

      return { statusCode: 200, message: 'Activation code sent successfully' };

    } catch (error) {
      const errMsg = error?.response?.data
        ? JSON.stringify(error.response.data)
        : error?.message || String(error);
      this.logger.error(`Error in sending activation code: ${errMsg}`);
      throw new Error(error.message || 'Failed to send activation code');
    }
  }

  async updateUserImage(data: UpdateUserImageDto) {
    try {
      const user = await this.prisma.prismaClient.user.update({
        where: { id: data.userId },
        data: { imageId: data.imageId },
        include: {
          image: true,          // Include the user's image
          organization: true,   // Include the user's organization
        },
      });

      this.logger.info(`User image updated successfully for user ID: ${data.userId}`);

      return { statusCode: 200, data: { user } };
    } catch (error) {
      this.logger.error(`Failed to update user image for user ID: ${data.userId}. Error: ${error.message}`);
      throw new Error(error.message || 'Failed to update user image');
    }
  }

  async changePassword(data: ChangePasswordDto) {
    const { oldPassword, newPassword, userId } = data;

    try {
      // Trouver l'utilisateur par ID
      const user = await this.prisma.prismaClient.user.findUnique({
        where: { id: userId },
      });

      if (!user) {
        throw new BadRequestException('Utilisateur non trouvé');
      }

      // Vérifier si l'ancien mot de passe est valide
      const isValidOldPassword = await bcrypt.compare(oldPassword, user.password);
      if (!isValidOldPassword) {
        throw new BadRequestException('L\'ancien mot de passe est incorrect');
      }

      // Hacher le nouveau mot de passe
      const hashedNewPassword = await bcrypt.hash(newPassword, 10);

      // Mettre à jour le mot de passe de l'utilisateur dans la base de données
      await this.prisma.prismaClient.user.update({
        where: { id: userId },
        data: { password: hashedNewPassword },
      });
      this.logger.info(`Password changed successfully for user ID: ${userId}`);

      return { statusCode: 200, message: 'Mot de passe changé avec succès' };
    } catch (error) {
      this.logger.error(`Failed to change password for user ID: ${userId}. Error: ${error.message}`);

      throw new BadRequestException(error.message || 'Échec du changement de mot de passe');
    }
  }

  async updateUser(id: number, data: UpdateUserDto) {
    try {
      const user = await this.prisma.prismaClient.user.update({
        where: { id },
        data: {
          firstname: data.firstname,
          lastname: data.lastname,
          phone: data.phone,
          organizationId: data.organizationId,
          function: data.function,
          isActive: data.isActive
        },
        include: {
          image: true,          // Include the user's image
          organization: true,   // Include the user's organization
        },

      });
      const token = await this.generateToken(user);
      this.logger.info(`User with ID ${id} updated successfully`);

      return { statusCode: 200, data: { user, token } };
    } catch (error) {
      this.logger.error(`Failed to update user with ID ${id}. Error: ${error.message}`);
      throw new Error(error.message || `Failed to Update User ${id}`);
    }
  }

  async generateToken(user: any) {
    const payload = { userId: user.id };
    return jwt.sign(payload, process.env.JWT_TOKEN, { expiresIn: '24h' });
  }

  async login(data: LoginUserDto) {
    try {
      const user = await this.prisma.prismaClient.user.findUnique({
        where: { email: data.email },
        include: { image: true, organization: true }
      });

      if (!user) {
        throw new BadRequestException('Mot de passe ou login incorrect');
      }

      const isValidPassword = await bcrypt.compare(data.password, user.password);
      if (!isValidPassword) {
        throw new BadRequestException('Mot de passe ou login incorrect');
      }

      const token = await this.generateToken(user);
      return { statusCode: 200, data: { user, token } };
    } catch (error) {
      throw new BadRequestException(error.message);
    }
  }

  async sendResetPasswordEmail(email: string) {
    try {
      const user = await this.prisma.prismaClient.user.findUnique({ where: { email } });

      if (!user) {
        return { statusCode: 400, message: "Utilisateur non trouvé" };
      }

      // Generate a reset token and store it
      const resetCode = Math.floor(1000 + Math.random() * 9000).toString(); // Generates a number between 1000 and 9999

      await this.prisma.prismaClient.user.update({
        where: { email },
        data: { resetCode }, // Ensure this field exists in your database
      });

      // Use the mail service to send the password reset code email
      await this.mailService.sendResetPasswordCode(user.email, resetCode);
      this.logger.info(`Reset password email sent successfully" ${user.id}`);

      return { statusCode: 200, message: "Reset password email sent successfully" };
    } catch (error) {
      this.logger.info(`Failed to send email ${error.message}}`);
      throw new Error(error.message || 'Failed to send email');
    }
  }

  async validateResetCode(data: ValidateResetCodeDto) {
    const { email, resetCode } = data; // Destructure properties from the DTO

    try {
      const user = await this.prisma.prismaClient.user.findUnique({ where: { email } });

      if (!user) {
        this.logger.error("Utilisateur non trouvé");
        return { statusCode: 400, message: "Utilisateur non trouvé" };
      }

      // Check if the reset code matches
      if (user.resetCode !== resetCode.toString()) {
        this.logger.error("Code de réinitialisation invalide");
        return { statusCode: 400, message: "Code de réinitialisation invalide" };
      }
      this.logger.info("Reset code validated successfully");

      return { statusCode: 200, message: "Reset code validated successfully" };

    } catch (error) {
      this.logger.error("Failed to validate reset code");

      throw new Error('Failed to validate reset code');
    }
  }

  async resetPassword(email: string, resetCode: string, newPassword: string) {
    // Find the user with the provided email
    const user = await this.prisma.prismaClient.user.findUnique({ where: { email } });

    if (!user) {
      this.logger.error(`resetPassword : User not found with email: ${email}`);

      throw new Error('User not found');
    }

    // Verify the reset token
    if (user.resetCode !== resetCode) {
      this.logger.error(`resetPassword : Invalid reset token for email: ${email}`);
      throw new Error('Invalid reset token');
    }

    // Hash the new password
    const hashedPassword = await bcrypt.hash(newPassword, 10);

    // Update the user's password and clear the reset token
    await this.prisma.prismaClient.user.update({
      where: { id: user.id },
      data: { password: hashedPassword, resetCode: null }, // Clear the reset token
    });
    this.logger.info(`resetPassword : Password reset successfully for email: ${email}`);

    return { statusCode: 200, message: 'Password reset successfully' };
  }

  async findOneById(id: number) {
    try {
      // Get the user with basic information
      const user = await this.prisma.prismaClient.user.findFirst({
        where: { id },
        include: {
          image: true,
          organization: true
        }
      });
      
      if (!user) {
        return { statusCode: 400, message: "User Not found" };
      }

      // Count the number of projects associated with the user
      const projectCount = await this.prisma.prismaClient.userProject.count({
        where: { userId: id }
      });

      // Count the number of events associated with the user
      const eventCount = await this.prisma.prismaClient.eventUser.count({
        where: { userId: id }
      });

      // Add the counts directly to the user object
      const userWithCounts = {
        ...user,
        projectCount,
        eventCount
      };

      this.logger.info(`User found with ID: ${id}, Projects: ${projectCount}, Events: ${eventCount}`);
      return { statusCode: 200, user: userWithCounts }
    } catch (error) {
      this.logger.error(`Failed to find user by ID: ${id}. Error: ${error.message}`);
      throw new Error(error.message || `Failed to Find User ${id}`);
    }
  }

  async findAll(id: number) {
    try {
      const users = await this.prisma.prismaClient.user.findMany({
        include: {
          image: true,
          organization: true
        }
      });
      return users;
    } catch (error) {
      this.logger.error(`Failed to Find All Projects. Error: ${error.message}`);

      throw new Error(error.message || "Failed to Find All Projects");
    }
  }

  async checkUserProjectPermission(userId: number, projectId: number, permissionSlug: string) {
    const permission = await this.prisma.prismaClient.permission.findFirst({ where: { slug: permissionSlug } });
    if (!permission) {
      return { status: 'KO', message: "Permission doesn't exist" };
    }
    const userProjectPermission = await this.prisma.prismaClient.userProjectPermission.findFirst({ where: { userId, projectId, permissionSlug: permission.slug } });
    if (!userProjectPermission) {
      return { status: 'KO', message: "User doesn't have a permission in this project" };
    }
    return { status: 'OK' };
  }

  async checkUserPermission(userId: number, permissionSlug: string) {
    const permission = await this.prisma.prismaClient.permission.findFirst({ where: { slug: permissionSlug } });
    if (!permission) {
      return { status: 'KO', message: "Permission doesn't exist" };
    }
    const userPermission = await this.prisma.prismaClient.userPermission.findFirst({ where: { userId, permissionSlug: permission.slug } });
    if (!userPermission) {
      return { status: 'KO', message: "User doesn't have a permission" };
    }
    return { status: 'OK' };
  }

  async deactivateUser(userId: number) {
    try {
      const threeMonthsFromNow = new Date();
      threeMonthsFromNow.setMonth(threeMonthsFromNow.getMonth() + 3);

      const user = await this.prisma.prismaClient.user.update({
        where: { id: userId },
        data: {
          isActive: false,
          deactivatedAt: new Date(),
          deletionScheduledAt: threeMonthsFromNow,
        },
      });

      if (!user) {
        throw new BadRequestException('Utilisateur non trouvé');
      }
      this.logger.info(`User account successfully deactivated with ID: ${userId}`);

      return { statusCode: 200, message: 'Compte utilisateur désactivé avec succès' };
    } catch (error) {
      this.logger.error(`Error during user deactivation for ID: ${userId}. Error: ${error.message}`);

      throw new BadRequestException(error.message || 'Erreur lors de la désactivation du compte');
    }
  }

  async reactivateUser(userId: number) {
    try {
      const user = await this.prisma.prismaClient.user.findUnique({
        where: { id: userId },
      });

      if (!user) {
        throw new BadRequestException('Utilisateur non trouvé');
      }

      if (user.deletionScheduledAt && user.deletionScheduledAt <= new Date()) {
        throw new BadRequestException('La période de réactivation a expiré');
      }

      await this.prisma.prismaClient.user.update({
        where: { id: userId },
        data: {
          isActive: true,
          deactivatedAt: null,
          deletionScheduledAt: null,
        },
      });
      this.logger.info(`User account successfully reactivated with ID: ${userId}`);

      return { statusCode: 200, message: 'Compte utilisateur réactivé avec succès' };
    } catch (error) {
      this.logger.error(`Error during user reactivation for ID: ${userId}. Error: ${error.message}`);
      throw new BadRequestException(error.message || 'Erreur lors de la réactivation du compte');
    }
  }

  
  async deactivateAdminUser(userId: number) {
    try {
 
      const user = await this.prisma.prismaClient.user.update({
        where: { id: userId },
        data: {
          isActive: false,
        
        },
      });

      if (!user) {
        throw new BadRequestException('Utilisateur non trouvé');
      }
      this.logger.info(`User account successfully deactivated with ID: ${userId}`);

      return { statusCode: 200, message: 'Compte utilisateur désactivé avec succès' };
    } catch (error) {
      this.logger.error(`Error during user deactivation for ID: ${userId}. Error: ${error.message}`);

      throw new BadRequestException(error.message || 'Erreur lors de la désactivation du compte');
    }
  }

  async reactivateAdminUser(userId: number) {
    try {
      const user = await this.prisma.prismaClient.user.findUnique({
        where: { id: userId },
      });

      if (!user) {
        throw new BadRequestException('Utilisateur non trouvé');
      }

      if (user.deletionScheduledAt && user.deletionScheduledAt <= new Date()) {
        throw new BadRequestException('La période de réactivation a expiré');
      }

      await this.prisma.prismaClient.user.update({
        where: { id: userId },
        data: {
          isActive: true,
          deactivatedAt: null,
          deletionScheduledAt: null,
        },
      });
      this.logger.info(`User account successfully reactivated with ID: ${userId}`);

      return { statusCode: 200, message: 'Compte utilisateur réactivé avec succès' };
    } catch (error) {
      this.logger.error(`Error during user reactivation for ID: ${userId}. Error: ${error.message}`);
      throw new BadRequestException(error.message || 'Erreur lors de la réactivation du compte');
    }
  }
  async makeAdmin(userId: number) {
    try {
      // Check if user exists
      const user = await this.prisma.prismaClient.user.findUnique({
        where: { id: userId },
      });

      if (!user) {
        throw new BadRequestException('Utilisateur non trouvé');
      }

      if (user.isAdmin) {
        throw new BadRequestException("L'utilisateur est déjà administrateur");
      }

      // Update user to admin
      const updatedUser = await this.prisma.prismaClient.user.update({
        where: { id: userId },
        data: { isAdmin: true },
        select: {
          id: true,
          email: true,
          firstname: true,
          lastname: true,
          isAdmin: true,
        },
      });

      this.logger.info(`User ${userId} has been granted admin privileges`);
      
      return {
        statusCode: 200,
        message: 'Droits administrateur accordés avec succès',
        data: updatedUser
      };
    } catch (error) {
      this.logger.error(`Failed to grant admin privileges to user ${userId}: ${error.message}`);
      if (error instanceof BadRequestException) {
        throw error;
      }
      throw new BadRequestException("Échec de l'octroi des droits administrateur");
    }
  }

  async inviteUser(inviteUserDto: InviteUserDto) {
    const { email } = inviteUserDto;
    
    try {
      // Check if the email already exists
      const existingUser = await this.prisma.prismaClient.user.findUnique({
        where: { email: email },
      });

      if (existingUser) {
        throw new BadRequestException('Un utilisateur avec cet email existe déjà');
      }

      // Extract first and last name from the email address
      const [firstName, lastName] = email.split('@')[0].split('.');

      // Generate a random password
      const plainPassword = this.generateRandomPassword(10);
      
      // Hash the password before storing
      const hashedPassword = await bcrypt.hash(plainPassword, 10);

      // Create the new user in the database
      const newUser = await this.prisma.prismaClient.user.create({
        data: {
          email: email.toLowerCase().trim(),
          firstname: firstName.charAt(0).toUpperCase() + firstName.slice(1),
          lastname: lastName ? lastName.charAt(0).toUpperCase() + lastName.slice(1) : '',
          password: hashedPassword,
          isActive: false,
        },
      });

      try {
        // Use the mail service to send the invitation email with the plain password
        await this.mailService.sendInvitationEmail(newUser.email, plainPassword);
        this.logger.info(`Invitation email sent successfully to: ${email}`);

        return {
            statusCode: 200,
            data: { newUser }
          
        };
      } catch (emailError) {
        // If email fails, delete the created user to maintain consistency
        await this.prisma.prismaClient.user.delete({
          where: { id: newUser.id }
        });
        this.logger.error(`Failed to send invitation email: ${emailError.message}`);
        throw new BadRequestException("L'invitation a été créée mais l'email n'a pas pu être envoyé");
      }
    } catch (error) {
      this.logger.error(`Error in inviteUser: ${error.message}`);
      if (error instanceof BadRequestException) {
        throw error;
      }
      throw new BadRequestException(error.message || "Une erreur s'est produite lors de l'invitation");
    }
  }

  async socialAuth(socialAuthDto: SocialAuthDto, isLogin: boolean = false) {
    try {
      let userInfo;

      switch (socialAuthDto.provider) {
        case SocialProvider.GOOGLE:
          userInfo = await this.validateGoogleToken(socialAuthDto.token);
          break;
        case SocialProvider.MICROSOFT:
          userInfo = await this.validateMicrosoftToken(socialAuthDto.token);
          break;
        case SocialProvider.APPLE:
          userInfo = await this.validateAppleToken(socialAuthDto.token);
          break;
        default:
          throw new Error('Invalid provider');
      }

      // Check if user exists
      let user = await this.prisma.prismaClient.user.findUnique({
        where: { email: userInfo.email },
      });

      if (user && !isLogin) {
        throw new BadRequestException(
          `Cette adresse e-mail est déjà associée à un compte ${socialAuthDto.provider.toLowerCase()}`,
        );
      }

      if (!user && isLogin) {
        throw new BadRequestException(
          `Aucun compte trouvé avec cette adresse e-mail`,
        );
      }

      if (!user) {
        // Create new user
        user = await this.prisma.prismaClient.user.create({
          data: {
            email: userInfo.email,
            firstname: userInfo.firstname,
            lastname: userInfo.lastname,
            isActive: true,
            isConfirmed: true,
          },
        });
      }

      // Generate JWT token using existing generateToken method
      const token = await this.generateToken(user);

      return {
        user: {
          id: user.id,
          email: user.email,
          firstname: user.firstname,
          lastname: user.lastname,
          isActive: user.isActive,
          isConfirmed: user.isConfirmed,
        },
        token,
      };
    } catch (error) {
      throw new Error(error.message || 'Social authentication failed');
    }
  }

  async validateGoogleToken(token: string) {
    try {
      const response = await axios.get(
        `https://oauth2.googleapis.com/tokeninfo?id_token=${token}`
      );
      
      const profile = response.data;
      
      if (!profile.email_verified) {
        throw new Error('Google account email not verified');
      }

      return {
        email: profile.email,
        firstname: profile.given_name,
        lastname: profile.family_name,
        socialId: profile.sub,
      };
    } catch (error) {
      throw new Error('Invalid Google token');
    }
  }

  async validateMicrosoftToken(token: string) {
    try {
      const response = await axios.get('https://graph.microsoft.com/v1.0/me', {
        headers: {
          Authorization: `Bearer ${token}`,
        },
      });

      const profile = response.data;

      return {
        email: profile.mail || profile.userPrincipalName,
        firstname: profile.givenName,
        lastname: profile.surname,
        socialId: profile.id,
      };
    } catch (error) {
      throw new Error('Invalid Microsoft token');
    }
  }

  async validateAppleToken(token: string) {
    try {
      const decodedToken = jwt.decode(token) as any;
      
      if (!decodedToken || !decodedToken.sub || !decodedToken.email) {
        throw new Error('Invalid Apple identity token');
      }

      return {
        email: decodedToken.email,
        firstname: decodedToken.name?.firstName,
        lastname: decodedToken.name?.lastName,
        socialId: decodedToken.sub,
      };
    } catch (error) {
      throw new Error('Invalid Apple token');
    }
  }

  /**
   * Update device token for a user
   * @param userId - The ID of the user
   * @param deviceToken - The device token to be updated
   * @returns The updated user object
   */
  async updateDeviceToken(userId: number, deviceToken: string) {
    try {
      // Check if user exists
      const user = await this.prisma.prismaClient.user.findUnique({
        where: { id: userId },
      });

      if (!user) {
        throw new Error('User not found');
      }

      // Update the user's device token
      const updatedUser = await this.prisma.prismaClient.user.update({
        where: { id: userId },
        data: { deviceToken },
      });

      this.logger.info(`Device token updated successfully for user ID: ${userId}`);

      return {
        statusCode: 200,
        message: 'Device token updated successfully',
        data: {
          id: updatedUser.id,
          email: updatedUser.email,
          deviceToken: updatedUser.deviceToken
        }
      };
    } catch (error) {
      this.logger.error(`Failed to update device token for user ID: ${userId}. Error: ${error.message}`);
      throw new Error(error.message || 'Failed to update device token');
    }
  }

  /**
   * Resend activation code to an existing user
   * @param email - The email of the user
   * @returns Success message or error
   */
  async resendActivationCode(email: string) {
    try {
      // Check if the user exists
      const existingUser = await this.prisma.prismaClient.user.findUnique({
        where: { email },
      });

      // If the user does not exist, throw an error
      if (!existingUser) {
        throw new Error('User with this email does not exist');
      }

      // If the user exists and is already active, throw an error
      if (existingUser.isActive) {
        throw new Error('User is already active');
      }

      // Generate a new 4-digit activation code
      const activationCode = Math.floor(1000 + Math.random() * 9000).toString(); // Generates a number between 1000 and 9999

      // Hash the activation code
      const hashedActivationCode = await bcrypt.hash(activationCode, 10);

      // Update the user with the new activation code
      await this.prisma.prismaClient.user.update({
        where: { email },
        data: {
          activationCode: hashedActivationCode,
        },
      });

      // Use the mail service to send the activation code email
      await this.mailService.sendActivationCode(email, activationCode);
      this.logger.info(`Activation code resent successfully to: ${email}`);

      return { statusCode: 200, message: 'Activation code resent successfully' };

    } catch (error) {
      this.logger.error(`Error in resending activation code to ${email}:`, error);
      throw new Error(error.message || 'Failed to resend activation code');
    }
  }

  /**
   * Delete a user permanently from the system
   * @param userId - The ID of the user to delete
   * @returns Success message or error
   */
  async deleteUser(userId: number) {
    try {
      // Check if the user exists
      const user = await this.prisma.prismaClient.user.findUnique({
        where: { id: userId },
      });

      if (!user) {
        throw new Error('User not found');
      }

      // Delete related records first to maintain referential integrity
      // Delete user permissions
      await this.prisma.prismaClient.userPermission.deleteMany({
        where: { userId },
      });

      // Delete user project permissions
      await this.prisma.prismaClient.userProjectPermission.deleteMany({
        where: { userId },
      });

      // Delete user projects
      await this.prisma.prismaClient.userProject.deleteMany({
        where: { userId },
      });

      // Delete event users
      await this.prisma.prismaClient.eventUser.deleteMany({
        where: { userId },
      });

      // Delete activity users
      await this.prisma.prismaClient.activityUser.deleteMany({
        where: { userId },
      });

      // Delete PV users
      await this.prisma.prismaClient.pVUser.deleteMany({
        where: { userId },
      });

      // Delete defect users
      await this.prisma.prismaClient.defectUser.deleteMany({
        where: { userId },
      });

      // Finally, delete the user
      await this.prisma.prismaClient.user.delete({
        where: { id: userId },
      });

      this.logger.info(`User with ID ${userId} has been permanently deleted`);
      return { statusCode: 200, message: 'User has been permanently deleted' };
    } catch (error) {
      this.logger.error(`Failed to delete user with ID ${userId}. Error: ${error.message}`);
      throw new Error(error.message || `Failed to delete user ${userId}`);
    }
  }
}
