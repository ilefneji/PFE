import { Injectable, Inject, Optional } from '@nestjs/common';
import * as winston from 'winston';
import * as path from 'path';
import * as fs from 'fs';
import * as dotenv from 'dotenv';
import { MailService } from './mail/mail.service';

dotenv.config(); // To load environment variables from the .env file

@Injectable()
export class WinstonLogger {
  private readonly logger: winston.Logger;
  private readonly logDir: string;
  private mailService: MailService | null = null;

  constructor(@Optional() @Inject(MailService) mailService?: MailService) {
    this.mailService = mailService || null;
    this.logDir = path.join(process.cwd(), 'logs');

    // Create the logger
    this.logger = winston.createLogger({
      format: winston.format.combine(
        winston.format.timestamp(),
        winston.format.printf(({ timestamp, level, message }) => {
          return `${timestamp} [${level}]: ${message}`;
        }),
      ),
      transports: [
        new winston.transports.File({
          filename: 'application.log',
          dirname: this.logDir,
        }),
      ],
    });

    // Add console transport in non-production environments
    if (process.env.APP_ENV !== 'production') {
      this.logger.add(new winston.transports.Console());
    }


  }

  private async sendErrorEmail() {
    if (!this.mailService) {
      // Silently skip — MailService is only available when WinstonLogger is DI-injected
      return;
    }

    // Construct an HTML email body with design
    const emailHtml = `
    <html>
      <head>
        <style>
          body {
            font-family: Arial, sans-serif;
            color: #333;
          }
          .container {
            max-width: 600px;
            margin: 0 auto;
            padding: 20px;
            background-color: #f4f4f4;
            border-radius: 8px;
            box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);
          }
          h2 {
            color: #d9534f;
            font-size: 24px;
          }
          p {
            font-size: 16px;
            line-height: 1.5;
          }
          .footer {
            font-size: 12px;
            color: #999;
            text-align: center;
            margin-top: 20px;
          }
        </style>
      </head>
      <body>
        <div class="container">
          <h2>Backend Issue Notification</h2>
          <p>We have detected a problem with the backend system. Our team has been notified and is currently investigating the issue.</p>
          <p>Thank you for your patience.</p>
          <div class="footer">
            <p>This is an automated message. Please do not reply to this email.</p>
          </div>
        </div>
      </body>
    </html>
    `;
  
    try {
      await this.mailService.sendEmail(
        process.env.ERROR_EMAIL, // Target email address from .env
        'Backend System Issue Notification',
        emailHtml,
        [{
          filename: 'application.log',
          path: path.join(this.logDir, 'application.log')
        }]
      );
      console.log('Error email sent successfully.');
    } catch (error) {
      console.error('Failed to send error email:', error);
    }
  }
  

  error(message: string, trace?: string) {
    this.logger.error(message);
    this.sendErrorEmail();
  }

  warn(message: string) {
    this.logger.warn(message);
  }

  debug(message: string) {
    this.logger.debug(message);
  }

  info(message: string) {
    this.logger.info(message);
  }
}
