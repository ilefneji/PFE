import { Module } from '@nestjs/common';
import { JournalChantierService } from './journal-chantier.service';
import { JournalChantierController } from './journal-chantier.controller';
import { PrismaModule } from '../prisma/prisma.module';
import { JournalChantierScheduler } from './entities/journal-chantier.scheduler';
import { MailModule } from '../mail/mail.module';

@Module({
  imports: [PrismaModule, MailModule],
  controllers: [JournalChantierController],
  providers: [JournalChantierService, JournalChantierScheduler],
  exports: [JournalChantierService, JournalChantierScheduler],
})
export class JournalChantierModule {}
