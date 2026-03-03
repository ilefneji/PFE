import { Test, TestingModule } from '@nestjs/testing';
import { UsersController } from './users.controller';
import { UsersService } from './users.service';
import { CreateUserDto } from './dto/create-user.dto';
import { LoginUserDto } from './dto/login-user.dto';
import { UnauthorizedException } from '@nestjs/common';
import { ResetPasswordDto } from './dto/reset-password.dto';

describe('UsersController', () => {
  let controller: UsersController;
  let service: UsersService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [UsersController],
      providers: [
        {
          provide: UsersService,
          useValue: {
            createUser: jest.fn(),
            generateToken: jest.fn(),
            login: jest.fn(),
            sendResetPasswordEmail: jest.fn(),
            resetPassword: jest.fn(),
            findOneById: jest.fn(),
          },
        },
      ],
    }).compile();

    controller = module.get<UsersController>(UsersController);
    service = module.get<UsersService>(UsersService);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });

  describe('register', () => {
    it('should register a new user', async () => {
      const createUserDto: CreateUserDto = {
        firstname: 'John',
        lastname: 'Doe',
        email: 'john.doe@example.com',
        phone: '123456789',
        password: 'password',
        imageId: null,
        resetToken: null
      };
      const user = { ...createUserDto, id: 1 };
      const token = 'fakeToken';

      jest.spyOn(service, 'createUser').mockResolvedValue(user);
      jest.spyOn(service, 'generateToken').mockResolvedValue(token);

      const result = await controller.register(createUserDto);

      expect(result).toEqual({ user, token });
    });
  });

  describe('login', () => {
    it('should login a user with valid credentials', async () => {
      const loginUserDto: LoginUserDto = {
        email: 'john.doe@example.com',
        password: 'password',
      };
      const user = {
        id: 1,
        firstname: 'John',
        lastname: 'Doe',
        email: 'john.doe@example.com',
        phone: '123456789',
        password: 'hashedPassword',
        imageId: null,
        resetToken: null
      };
      const token = 'fakeToken';
  
      jest.spyOn(service, 'login').mockResolvedValue({ user, token });
  
      const result = await controller.login(loginUserDto);
  
      expect(result).toEqual({ user, token });
    });
  
    it('should throw an error with invalid credentials', async () => {
      const loginUserDto: LoginUserDto = {
        email: 'john.doe@example.com',
        password: 'invalidPassword',
      };
  
      jest.spyOn(service, 'login').mockRejectedValue(new UnauthorizedException('Invalid credentials'));
  
      await expect(controller.login(loginUserDto)).rejects.toThrowError(new UnauthorizedException('Invalid credentials'));
    });
  });

  describe('forgotPassword', () => {
    it('should send a reset password email for a valid user', async () => {
      const email = 'john.doe@example.com';
      const user = {
        id: 1,
        firstname: 'John',
        lastname: 'Doe',
        email: 'john.doe@example.com',
        phone: '123456789',
        password: 'hashedPassword',
      };
  
      jest.spyOn(service, 'sendResetPasswordEmail').mockResolvedValue();
  
      const result = await controller.forgotPassword({ email });
  
      expect(result).toEqual({ message: 'Email sent' });
    });
  
    it('should throw an error for an invalid user', async () => {
      const email = 'invalid@example.com';
  
      jest.spyOn(service, 'sendResetPasswordEmail').mockRejectedValue(new Error('User not found'));
  
      await expect(controller.forgotPassword({ email })).rejects.toThrowError(new Error('User not found'));
    });
  });
  
  describe('resetPassword', () => {
    it('should reset the password for a valid reset token', async () => {
      const resetPasswordDto: ResetPasswordDto = {
        token: 'validToken',
        password: 'newPassword',
      };
      const resetRequest = { email: 'john.doe@example.com' };
  
      jest.spyOn(service, 'resetPassword').mockResolvedValue();
  
      const result = await controller.resetPassword(resetPasswordDto);
  
      expect(result).toEqual({ message: 'Password reset successfully' });
    });
  
    it('should throw an error for an invalid or expired reset token', async () => {
      const resetPasswordDto: ResetPasswordDto = {
        token: 'invalidToken',
        password: 'newPassword',
      };
  
      jest.spyOn(service, 'resetPassword').mockRejectedValue(new Error('Invalid or expired token'));
  
      await expect(controller.resetPassword(resetPasswordDto)).rejects.toThrowError(new Error('Invalid or expired token'));
    });
  });
  
});
