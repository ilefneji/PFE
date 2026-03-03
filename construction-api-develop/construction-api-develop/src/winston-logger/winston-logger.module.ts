import { Module } from '@nestjs/common';
import { WinstonLogger } from '../winston-logger.config';
import { MailModule } from '../mail/mail.module';

@Module({
  imports: [MailModule],
  providers: [WinstonLogger],
  exports: [WinstonLogger],
})
export class WinstonLoggerModule {}
