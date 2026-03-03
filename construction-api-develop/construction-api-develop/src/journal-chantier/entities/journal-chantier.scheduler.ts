import { Injectable, Logger } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { MailService } from '../../mail/mail.service';
import { PrismaService } from '../../prisma/prisma.service';
import * as PDFDocument from 'pdfkit';
//journal-chantier.scheduler.ts
@Injectable()
export class JournalChantierScheduler {
  // Cron chaque soir à 19h Africa/Tunis
  @Cron('57 16 * * *', { timeZone: 'Africa/Tunis' })
  async sendEveningJournals() {
    this.logger.log('⏰ 19:00 => Envoi automatique des journaux de chantier...');

    const today = this.getTodayParts();

    const journals = await this.prisma.prismaClient.journalChantier.findMany({
      where: {
        jour: today.jour,
        mois: today.mois,
        annee: today.annee,
        sentAt: null,
      },
      include: { project: true },
    });

    for (const journal of journals) {
      const members = await this.prisma.prismaClient.userProject.findMany({
        where: { projectId: journal.projectId },
        include: { user: true },
      });

      const recipients = members
        .map((m) => m.user?.email)
        .filter((e): e is string => !!e);

      if (recipients.length > 0) {
        const projectName =
          journal.project?.name
            ?.replace(/[^a-zA-Z0-9-_]/g, '_')
          ?? `project-${journal.projectId}`;

        const subject = `Journal de chantier – ${journal.project?.name ?? `Projet ${journal.projectId}`} – ${journal.jour}/${journal.mois}/${journal.annee}`;
        const html = this.buildJournalHtml(journal);
        const pdfBuffer = await this.buildJournalPdf(journal);

        await this.mailService.sendEmail(recipients, subject, html, [
          {
            filename: `journal-chantier-${projectName}-${journal.jour}-${journal.mois}-${journal.annee}.pdf`,
            content: pdfBuffer,
          },
        ]);
      }

      await this.prisma.prismaClient.journalChantier.update({
        where: { id: journal.id },
        data: { sentAt: new Date() },
      });

      this.logger.log(`✅ Journal ${journal.id} envoyé (projet ${journal.projectId})`);
    }
  }

  // Cron chaque matin à 6h Africa/Tunis
  @Cron('22 01 * * *', { timeZone: 'Africa/Tunis' })
  async createDailyJournals() {
    this.logger.log('⏰ 01:34 => Création automatique des journaux de chantier...');

    const projects = await this.prisma.prismaClient.project.findMany({
      where: { isActive: true },
      select: { id: true },
    });

    const systemUser = await this.prisma.prismaClient.user.findFirst({
      where: { isAdmin: true },
      select: { id: true },
    });

    const { jour, mois, annee } = this.formatTnDate(new Date());

    for (const project of projects) {
      const existing = await this.prisma.prismaClient.journalChantier.findFirst({
        where: { projectId: project.id, jour, mois, annee },
      });

      // ✅ If journal already exists => do NOTHING (no mail)
      if (existing) continue;

      // ✅ Create journal
      const journal = await this.prisma.prismaClient.journalChantier.create({
        data: {
          project: { connect: { id: project.id } },
          user: { connect: { id: systemUser?.id ?? 1 } },
          jour,
          mois,
          annee,
          meteo: 'N/A',
          accidents: null,
          materiaux: null,
          essaisControle: null,
          experience: null,
          observations: null,
          // reminderSentAt: new Date(), // optional if field exists
        },
      });

      // ✅ Send reminder ONLY for newly created journal
      await this.sendJournalFillReminder(project.id, jour, mois, annee);

      // ✅ If you still want to store reminderSentAt, keep this
      // (ONLY if your schema has reminderSentAt)
      await this.prisma.prismaClient.journalChantier.update({
        where: { id: journal.id },
        data: { reminderSentAt: new Date() },
      });

      this.logger.log(`✅ Journal créé + rappel envoyé (journal=${journal.id}, project=${project.id})`);
    }
  }


  private async sendJournalFillReminder(
    projectId: number,
    jour: number,
    mois: number,
    annee: number,
  ) {
    // 1) Get project name
    const project = await this.prisma.prismaClient.project.findUnique({
      where: { id: projectId },
      select: { name: true },
    });

    const projectName = project?.name ?? `Projet #${projectId}`;

    // 2) Get recipients (all members in project)
    const members = await this.prisma.prismaClient.userProject.findMany({
      where: { projectId },
      select: { user: { select: { email: true } } },
    });

    const recipients = Array.from(
      new Set(
        members
          .map((m) => m.user?.email)
          .filter((e): e is string => !!e && e.includes('@')),
      ),
    );

    if (recipients.length === 0) {
      this.logger.warn(`[Reminder] No recipients for projectId=${projectId}`);
      return;
    }

    // 3) Find journals of that day (maybe multiple orgs)
    const journals = await this.prisma.prismaClient.journalChantier.findMany({
      where: { projectId, jour, mois, annee },
      select: { id: true, reminderSentAt: true },
    });

    if (journals.length === 0) {
      this.logger.warn(
        `[Reminder] No journals found for projectId=${projectId} date=${jour}/${mois}/${annee}`,
      );
      return;
    }

    // 4) If ALL journals already reminded => skip
    const allAlreadyReminded = journals.every((j) => !!j.reminderSentAt);
    if (allAlreadyReminded) {
      this.logger.log(
        `[Reminder] Already sent for projectId=${projectId} date=${jour}/${mois}/${annee}`,
      );
      return;
    }

    // 5) Send ONE email (professional but simple)
    const subject = `Journal de chantier – ${projectName} – ${jour}/${mois}/${annee}`;

    const html = `
<!DOCTYPE html>
<html lang="fr">
<body style="font-family: Arial, sans-serif;">
  <p>Bonjour,</p>

  <p>
    Le journal de chantier du <b>${jour}/${mois}/${annee}</b>
    pour le projet <b>${projectName}</b> a été créé.
  </p>

  <p>
    Merci de vous connecter à l’application afin de compléter les informations du jour.
  </p>

  <p>Cordialement,<br/>PI Project</p>
</body>
</html>`;

    await this.mailService.sendSimpleEmail(recipients, subject, html);

    // 6) Mark ALL journals as reminded (prevents multiple sends)
    await this.prisma.prismaClient.journalChantier.updateMany({
      where: { projectId, jour, mois, annee, reminderSentAt: null },
      data: { reminderSentAt: new Date() },
    });

    this.logger.log(
      `[Reminder] Sent to ${recipients.length} recipients for projectId=${projectId} date=${jour}/${mois}/${annee}`,
    );
  }

  private formatTnDate(d: Date) {
    const now = new Date(d.toLocaleString('en-US', { timeZone: 'Africa/Tunis' }));
    return {
      now,
      jour: now.getDate(),
      mois: now.getMonth() + 1,
      annee: now.getFullYear(),
    };
  }
  //////////////////////////////////////////////////////////
  private readonly logger = new Logger(JournalChantierScheduler.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly mailService: MailService,
  ) {
  }

  // Every day at 00:00 Africa/Tunis time
  //@Cron('0 * * * * *', { timeZone: 'Africa/Tunis' })
  async sendDailyJournals() {
    this.logger.log('⏰ 00:00 => Start sending daily chantier journals...');

    const today = this.getTodayParts();
    const journals = await this.prisma.prismaClient.journalChantier.findMany({
      where: {
        jour: today.jour,
        mois: today.mois,
        annee: today.annee,
        sentAt: null,
      },
      include: { project: true },
    });

    if (journals.length === 0) {
      this.logger.log('✅ No journals to send today.');
      return;
    }

    for (const journal of journals) {
      try {
        const members = await this.prisma.prismaClient.userProject.findMany({
          where: { projectId: journal.projectId },
          include: { user: true },
        });

        const recipients = members
          .map((m) => m.user?.email)
          .filter((e): e is string => !!e);

        if (recipients.length === 0) {
          this.logger.warn(`⚠️ No recipients for projectId=${journal.projectId}`);
          continue;
        }

        const subject = `Journal de chantier - ${journal.jour}/${journal.mois}/${journal.annee}`;
        const html = this.buildJournalHtml(journal);

        // Generate PDF
        const pdfBuffer = await this.buildJournalPdf(journal);

        // Send email with PDF attachment
        await this.mailService.sendEmail(recipients, subject, html, [
          {
            filename: `journal-chantier-${journal.jour}-${journal.mois}-${journal.annee}.pdf`,
            content: pdfBuffer,
          },
        ]);

        // Mark as sent
        await this.prisma.prismaClient.journalChantier.update({
          where: { id: journal.id },
          data: { sentAt: new Date() },
        });

        this.logger.log(
          `✅ Sent journal ${journal.id} (PDF) to ${recipients.length} users`,
        );
      } catch (err: any) {
        this.logger.error(`❌ Failed sending journal ${journal.id}`, err?.stack || err);
      }
    }
  }

  // ---------------------------------------------------------------------------
  // PDF generation with pdfkit
  // ---------------------------------------------------------------------------
  private buildJournalPdf(journal: any): Promise<Buffer> {
    return new Promise((resolve, reject) => {
      const doc = new PDFDocument({ size: 'A4', margin: 50 });
      const chunks: Uint8Array[] = [];

      doc.on('data', (chunk: Uint8Array) => chunks.push(chunk));
      doc.on('end', () => resolve(Buffer.concat(chunks)));
      doc.on('error', reject);

      const safe = (v: any) =>
        v === null || v === undefined || v === '' ? '-' : String(v);

      const projectName = journal.project?.name ?? `Projet #${journal.projectId}`;
      const dateStr = `${String(journal.jour).padStart(2, '0')}/${String(journal.mois).padStart(2, '0')}/${journal.annee}`;

      // ── Header ──────────────────────────────────────────────────
      doc
        .fontSize(22)
        .font('Helvetica-Bold')
        .fillColor('#2c3e50')
        .text('Journal de Chantier', { align: 'center' });

      doc.moveDown(0.3);
      doc
        .fontSize(14)
        .font('Helvetica')
        .fillColor('#7f8c8d')
        .text(projectName, { align: 'center' });

      doc.moveDown(0.3);
      doc
        .fontSize(12)
        .fillColor('#95a5a6')
        .text(`Date : ${dateStr}`, { align: 'center' });

      doc.moveDown(0.8);

      // ── Divider ─────────────────────────────────────────────────
      doc
        .strokeColor('#bdc3c7')
        .lineWidth(1)
        .moveTo(50, doc.y)
        .lineTo(545, doc.y)
        .stroke();

      doc.moveDown(1);

      // ── Sections ────────────────────────────────────────────────
      const sections: { label: string; value: string }[] = [
        { label: 'Météo', value: safe(journal.meteo) },
        { label: 'Accidents', value: safe(journal.accidents) },
        { label: 'Matériaux', value: safe(journal.materiaux) },
        { label: 'Essais de contrôle', value: safe(journal.essaisControle) },
        { label: 'Expérience', value: safe(journal.experience) },
        { label: 'Observations', value: safe(journal.observations) },
      ];

      for (const section of sections) {
        doc
          .fontSize(13)
          .font('Helvetica-Bold')
          .fillColor('#2c3e50')
          .text(section.label);

        doc
          .fontSize(11)
          .font('Helvetica')
          .fillColor('#333333')
          .text(section.value, { indent: 10 });

        doc.moveDown(0.6);
      }

      // ── Footer ──────────────────────────────────────────────────
      doc.moveDown(1);
      doc
        .strokeColor('#bdc3c7')
        .lineWidth(0.5)
        .moveTo(50, doc.y)
        .lineTo(545, doc.y)
        .stroke();

      doc.moveDown(0.5);
      doc
        .fontSize(9)
        .fillColor('#95a5a6')
        .text(
          `Généré automatiquement le ${new Date().toLocaleString('fr-FR', { timeZone: 'Africa/Tunis' })} — PI Project`,
          { align: 'center' },
        );

      doc.end();
    });
  }

  // ---------------------------------------------------------------------------
  // Send a single journal by ID (used on creation)
  // ---------------------------------------------------------------------------
  async sendJournalById(journalId: string): Promise<void> {
    const journal = await this.prisma.prismaClient.journalChantier.findUnique({
      where: { id: journalId },
      include: { project: true },
    });

    if (!journal) {
      this.logger.warn(`Journal ${journalId} not found, skipping send.`);
      return;
    }

    if (journal.sentAt) {
      this.logger.log(`Journal ${journalId} already sent, skipping.`);
      return;
    }

    const members = await this.prisma.prismaClient.userProject.findMany({
      where: { projectId: journal.projectId },
      include: { user: true },
    });

    const recipients = members
      .map((m) => m.user?.email)
      .filter((e): e is string => !!e);

    if (recipients.length === 0) {
      this.logger.warn(`⚠️ No recipients for projectId=${journal.projectId}`);
      return;
    }

    const subject = `Journal de chantier - ${journal.jour}/${journal.mois}/${journal.annee}`;
    const html = this.buildJournalHtml(journal);
    const pdfBuffer = await this.buildJournalPdf(journal);

    await this.mailService.sendEmail(recipients, subject, html, [
      {
        filename: `journal-chantier-${journal.jour}-${journal.mois}-${journal.annee}.pdf`,
        content: pdfBuffer,
      },
    ]);

    await this.prisma.prismaClient.journalChantier.update({
      where: { id: journal.id },
      data: { sentAt: new Date() },
    });

    this.logger.log(
      `✅ Sent journal ${journal.id} (PDF) to ${recipients.length} users`,
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------
  private getTodayParts() {
    const now = new Date();
    const tunisDate = new Date(
      now.toLocaleString('en-US', { timeZone: 'Africa/Tunis' }),
    );
    return {
      jour: tunisDate.getDate(),
      mois: tunisDate.getMonth() + 1,
      annee: tunisDate.getFullYear(),
    };
  }

  private buildJournalHtml(j: any) {
    const safe = (v: any) => (v === null || v === undefined || v === '' ? '-' : v);

    return `
      <div style="font-family: Arial, sans-serif">
        <h2>Journal de chantier</h2>
        <p><b>Date:</b> ${j.jour}/${j.mois}/${j.annee}</p>
        <hr/>
        <p><b>Météo:</b> ${safe(j.meteo)}</p>
        <p><b>Accidents:</b> ${safe(j.accidents)}</p>
        <p><b>Matériaux:</b> ${safe(j.materiaux)}</p>
        <p><b>Essais de contrôle:</b> ${safe(j.essaisControle)}</p>
        <p><b>Expérience:</b> ${safe(j.experience)}</p>
        <p><b>Observations:</b> ${safe(j.observations)}</p>
      </div>
    `;
  }
}