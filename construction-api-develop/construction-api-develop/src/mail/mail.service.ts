import { Injectable, Logger } from '@nestjs/common';
import { format } from 'date-fns';
import { fr } from 'date-fns/locale';
import * as fs from 'fs';
import axios, { AxiosError } from 'axios';

type AttachmentInput = { filename: string; content?: Buffer; path?: string };

@Injectable()
export class MailService {
  private readonly logger = new Logger(MailService.name);

  private readonly apiUrl = 'https://api.brevo.com/v3/smtp/email';
  private readonly apiKey: string;
  private readonly fromEmail: string;
  private readonly fromName: string;

  constructor() {
    this.apiKey = process.env.BREVO_API_KEY ?? '';
    this.fromEmail = process.env.BREVO_FROM_EMAIL ?? '';
    this.fromName = process.env.BREVO_FROM_NAME ?? '';

    // ✅ Debug rapide (sans exposer la clé entière)
    this.logger.log(
      `Brevo config loaded: apiKey=${this.apiKey ? 'OK' : 'MISSING'}, fromEmail=${this.fromEmail || 'MISSING'}, fromName=${this.fromName || 'MISSING'}`,
    );

    // Optionnel: afficher juste le début de la clé (pour vérifier que c'est la bonne)
    if (this.apiKey) {
      this.logger.log(`Brevo API key prefix: ${this.apiKey.slice(0, 12)}...`);
    }
  }

  private assertBrevoConfig() {
    if (!this.apiKey) {
      throw new Error('BREVO_API_KEY is missing (check .env and ConfigModule)');
    }
    if (!this.fromEmail) {
      throw new Error('BREVO_FROM_EMAIL is missing (check .env)');
    }
    if (!this.fromName) {
      throw new Error('BREVO_FROM_NAME is missing (check .env)');
    }
  }
 
  /**
   * Send an email using Brevo API
   */
  async sendEmail(
    to: string | string[],
    subject: string,
    html: string,
    attachments?: AttachmentInput[],
    excludeEmail?: string,
  ): Promise<boolean> {
    this.assertBrevoConfig();

    const recipients = Array.isArray(to) ? to : [to];
    const filteredRecipients = excludeEmail
      ? recipients.filter((email) => email !== excludeEmail)
      : recipients;

    if (filteredRecipients.length === 0) {
      this.logger.warn('No recipients after filtering, email will not be sent.');
      return false;
    }

    const toArray = filteredRecipients.map((email) => ({
      email,
      name: email.includes('@') ? email.split('@')[0] : email,
    }));

    const payload: any = {
      sender: {
        name: this.fromName,
        email: this.fromEmail,
      },
      to: toArray,
      subject,
      htmlContent: html,
    };

    if (attachments && attachments.length > 0) {
      payload.attachment = attachments
        .map((attachment) => {
          if (attachment.content) {
            return {
              name: attachment.filename,
              content: attachment.content.toString('base64'),
            };
          }
          if (attachment.path) {
            if (!fs.existsSync(attachment.path)) {
              this.logger.error(`Attachment file not found: ${attachment.path}`);
              throw new Error(`Attachment not found: ${attachment.path}`);
            }
            const content = fs.readFileSync(attachment.path);
            return {
              name: attachment.filename,
              content: content.toString('base64'),
            };
          }
          return null;
        })
        .filter(Boolean);
    }

    try {
      const response = await axios.post(this.apiUrl, payload, {
        headers: {
          accept: 'application/json',
          'api-key': this.apiKey,
          'content-type': 'application/json',
        },
        timeout: 15000, // ✅ 15s
      });

      this.logger.log(`Email sent successfully to=${filteredRecipients.join(', ')} subject="${subject}"`);
      // Brevo renvoie souvent { messageId: '...' }
      this.logger.debug(`Brevo response: ${JSON.stringify(response.data)}`);
      return true;
    } catch (err) {
      const error = err as AxiosError<any>;

      const status = error.response?.status;
      const data = error.response?.data;
      const headers = error.response?.headers;
      const msg = error.message;

      // ✅ LOGS ULTRA IMPORTANTS (tu verras le vrai "type" d'erreur)
      this.logger.error(`Brevo sendEmail failed: status=${status ?? 'NO_STATUS'} message=${msg}`);
      if (data) this.logger.error(`Brevo error data: ${JSON.stringify(data)}`);
      // Optionnel: parfois il y a un header utile pour debug
      if (headers) this.logger.debug(`Brevo response headers: ${JSON.stringify(headers)}`);

      // ✅ On remonte une erreur claire
      throw new Error(
        `Brevo send failed (${status ?? 'no-status'}): ${JSON.stringify(data ?? { message: msg })}`,
      );
    }
  }
 async sendSimpleEmail(
  to: string | string[],
  subject: string,
  html: string,
  excludeEmail?: string,
): Promise<boolean> {
  this.assertBrevoConfig();

  const recipients = Array.isArray(to) ? to : [to];
  const filteredRecipients = excludeEmail
    ? recipients.filter((email) => email !== excludeEmail)
    : recipients;

  if (filteredRecipients.length === 0) {
    this.logger.warn('No recipients after filtering, email will not be sent.');
    return false;
  }

  const toArray = filteredRecipients.map((email) => ({
    email,
    name: email.includes('@') ? email.split('@')[0] : email,
  }));

  const payload: any = {
    sender: {
      name: this.fromName,
      email: this.fromEmail,
    },
    to: toArray,
    subject,
    htmlContent: html,
  };

  try {
    const response = await axios.post(this.apiUrl, payload, {
      headers: {
        accept: 'application/json',
        'api-key': this.apiKey,
        'content-type': 'application/json',
      },
      timeout: 15000,
    });

    this.logger.log(
      `Simple email sent successfully to=${filteredRecipients.join(', ')} subject="${subject}"`,
    );

    this.logger.debug(`Brevo response: ${JSON.stringify(response.data)}`);

    return true;
  } catch (err) {
    const error = err as AxiosError<any>;

    const status = error.response?.status;
    const data = error.response?.data;
    const msg = error.message;

    this.logger.error(
      `Brevo simpleEmail failed: status=${status ?? 'NO_STATUS'} message=${msg}`,
    );

    if (data) this.logger.error(`Brevo error data: ${JSON.stringify(data)}`);

    throw new Error(
      `Brevo simpleEmail failed (${status ?? 'no-status'}): ${JSON.stringify(
        data ?? { message: msg },
      )}`,
    );
  }
}
  /**
   * Send an activation code email
   */
  async sendActivationCode(email: string, activationCode: string) {
    const htmlContent = `
    <!DOCTYPE html>
    <html lang="fr">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Activation de Compte</title>
        <style>
            body { font-family: Arial, sans-serif; background-color: #f4f4f4; margin: 0; padding: 20px; }
            .container { max-width: 600px; margin: auto; background-color: #ffffff; border-radius: 8px; box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1); padding: 20px; }
            h1 { color: #4A90E2; font-size: 28px; text-align: center; margin-bottom: 20px; }
            p { color: #333; line-height: 1.6; font-size: 16px; }
            .code { display: block; background-color: #f9f9f9; border: 1px solid #4A90E2; padding: 10px; font-size: 24px; font-weight: bold; text-align: center; margin: 20px 0; border-radius: 4px; }
            .footer { text-align: center; margin-top: 30px; color: #777; font-size: 14px; }
        </style>
    </head>
    <body>
        <div class="container">
            <h1>Bienvenue chez PI Project</h1>
            <p>Cher utilisateur,</p>
            <p>Votre code d'activation est :</p>
            <span class="code">${activationCode}</span>
            <p>Veuillez utiliser ce code pour activer votre compte.</p>
            <p>Cordialement,</p>
            <p>L'équipe PI Project</p>
            <div class="footer">
                <p>&copy; ${new Date().getFullYear()} PI Project. Tous droits réservés.</p>
            </div>
        </div>
    </body>
    </html>`;

    const pdfPath = 'assets/zetabox.pdf';

    return this.sendEmail(email, "Votre Code d'Activation", htmlContent, [
      { filename: 'zetabox.pdf', path: pdfPath },
    ]);
  }

  /**
   * Send a password reset code email
   */
  async sendResetPasswordCode(email: string, resetCode: string) {
    const htmlContent = `
    <!DOCTYPE html>
    <html lang="fr">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Réinitialisation de Mot de Passe</title>
        <style>
            body { font-family: Arial, sans-serif; background-color: #f4f4f4; margin: 0; padding: 20px; }
            .container { max-width: 600px; margin: auto; background-color: #ffffff; border-radius: 8px; box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1); padding: 20px; }
            h1 { color: #4A90E2; font-size: 28px; text-align: center; margin-bottom: 20px; }
            p { color: #333; line-height: 1.6; font-size: 16px; }
            .code { display: block; background-color: #f9f9f9; border: 1px solid #4A90E2; padding: 10px; font-size: 24px; font-weight: bold; text-align: center; margin: 20px 0; border-radius: 4px; }
            .footer { text-align: center; margin-top: 30px; color: #777; font-size: 14px; }
        </style>
    </head>
    <body>
        <div class="container">
            <h1>Réinitialisation de Mot de Passe</h1>
            <p>Votre code de réinitialisation est :</p>
            <span class="code">${resetCode}</span>
            <p>Si vous n'êtes pas à l'origine de cette demande, ignorez cet email.</p>
            <p>Cordialement,</p>
            <p>L'équipe de Support</p>
            <div class="footer">
                <p>&copy; ${new Date().getFullYear()} PI Project. Tous droits réservés.</p>
            </div>
        </div>
    </body>
    </html>`;

    return this.sendEmail(email, 'Réinitialisation de Mot de Passe', htmlContent);
  }

  /**
   * Send an invitation email with user credentials
   */
  async sendInvitationEmail(email: string, password: string) {
    const htmlContent = `
    <!DOCTYPE html>
    <html lang="fr">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Invitation</title>
        <style>
            body { font-family: Arial, sans-serif; background-color: #f4f4f4; padding: 20px; }
            .container { max-width: 600px; margin: auto; background-color: #ffffff; padding: 20px; border-radius: 8px; }
            h1 { color: #4A90E2; text-align: center; }
            p { font-size: 16px; color: #333; }
            .btn { display: inline-block; margin-top: 20px; padding: 10px 20px; background-color: #4A90E2; color: white; text-decoration: none; border-radius: 5px; font-size: 16px; }
        </style>
    </head>
    <body>
        <div class="container">
            <h1>Invitation à rejoindre PI Project</h1>
            <p>Bonjour,</p>
            <p>Voici vos identifiants :</p>
            <p><strong>Email : ${email}</strong></p>
            <p><strong>Mot de passe : ${password}</strong></p>
            <a href="constructionApp://feature" class="btn">Ouvrir l'application</a>
            <p>Cordialement,</p>
            <p>L'équipe de PI Project</p>
        </div>
    </body>
    </html>`;

    return this.sendEmail(email, 'Invitation à rejoindre PI Project', htmlContent);
  }

  /**
   * Send an event invitation email
   */
  async sendEventInvitation(recipientEmails: string[], event: any, inviterName: string) {
    const eventDate = format(new Date(event.date), 'EEEE d MMMM yyyy', { locale: fr });

    const htmlContent = `
    <!DOCTYPE html>
    <html lang="fr">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Invitation à l'événement</title>
        <style>
            body { font-family: Arial, sans-serif; background-color: #f4f4f4; padding: 20px; }
            .container { max-width: 600px; margin: auto; background-color: #ffffff; padding: 20px; border-radius: 8px; }
            h1 { color: #4A90E2; text-align: center; }
            p { font-size: 16px; color: #333; }
        </style>
    </head>
    <body>
        <div class="container">
            <h1>Invitation à l'événement: ${event.name}</h1>
            <p>Bonjour,</p>
            <p>Vous êtes invité à participer à l'événement <strong>${event.name}</strong>.</p>
            <p><strong>Invité par:</strong> ${inviterName}</p>
            <p><strong>Date:</strong> ${eventDate}</p>
            <p><strong>Heure:</strong> de ${event.startHour} à ${event.endHour}</p>
            <p><strong>Lieu:</strong> ${event.zone || 'Non spécifié'}</p>
        </div>
    </body>
    </html>`;

    return this.sendEmail(recipientEmails, `Invitation à l'événement: ${event.name}`, htmlContent);
  }

  /**
   * Send a project invitation email
   */
  async sendProjectInvitation(recipientEmails: string[], project: any, userNames: any[]) {
    const formattedStartDate = format(new Date(project.startDate), 'd MMMM yyyy', { locale: fr });
    const formattedEndDate = format(new Date(project.endDate), 'd MMMM yyyy', { locale: fr });

    const htmlContent = `
    <!DOCTYPE html>
    <html lang="fr">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Invitation projet</title>
        <style>
            body { font-family: Arial, sans-serif; background-color: #f4f4f4; padding: 20px; }
            .container { max-width: 600px; margin: auto; background-color: #ffffff; padding: 20px; border-radius: 8px; }
            h1 { color: #4A90E2; text-align: center; }
            p { font-size: 16px; color: #333; }
            .button { background-color: #4A90E2; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px; font-weight: bold; }
        </style>
    </head>
    <body>
        <div class="container">
            <h1>Invitation à rejoindre le projet: ${project.name}</h1>
            <p><strong>Participants:</strong> ${userNames.map((n) => n.firstname + ' ' + n.lastname).join(', ')}</p>
            <p><strong>Description:</strong> ${project.description}</p>
            <p><strong>Budget:</strong> ${project.budget} TND</p>
            <p><strong>Localisation:</strong> ${project.localisation}</p>
            <p><strong>Délais:</strong> ${project.delai} ${project.delai_unity}</p>
            <p><strong>Dates:</strong> Du ${formattedStartDate} au ${formattedEndDate}</p>
            <a href="${project.projectLink}" class="button">Rejoindre le projet</a>
        </div>
    </body>
    </html>`;

    return this.sendEmail(recipientEmails, `Invitation à rejoindre le projet: ${project.name}`, htmlContent);
  }

  /**
   * Send a PV notification email with PDF attachment
   */
  async sendPvNotification(recipientEmails: string[], pdfBuffer: Buffer) {
    return this.sendEmail(
      recipientEmails,
      'Notification du PV',
      'Veuillez trouver le Procès-Verbal en pièce jointe.',
      [{ filename: 'PV.pdf', content: pdfBuffer }],
    );
  }

  /**
   * Send an error notification email with log attachment
   */
  async sendErrorNotification(logPath: string) {
    const htmlContent = `
    <html>
      <body>
        <h2>Backend Issue Notification</h2>
        <p>Problème détecté sur le backend. Voir le log en pièce jointe.</p>
      </body>
    </html>`;

    return this.sendEmail(
      process.env.ERROR_EMAIL ?? 'error_notifications@example.com',
      'Backend System Issue Notification',
      htmlContent,
      [{ filename: 'application.log', path: logPath }],
    );
  }

  /**
   * Send a subscription code email to project owner
   */
  async sendSubscriptionCode(email: string, projectName: string, subscriptionCode: string, numberOfMembers: number) {
    const htmlContent = `
    <!DOCTYPE html>
    <html lang="fr">
    <body>
      <h2>Code d'Abonnement - ${projectName}</h2>
      <p>Voici votre code : <b>${subscriptionCode}</b></p>
      <p>Membres autorisés : ${numberOfMembers}</p>
      <p>Date : ${format(new Date(), 'd MMMM yyyy', { locale: fr })}</p>
    </body>
    </html>`;

    return this.sendEmail(email, `Code d'Abonnement pour ${projectName}`, htmlContent);
  }

  /**
   * Send a notification when a subscription code is used
   */
  async sendSubscriptionCodeUsageNotification(
    email: string,
    projectName: string,
    subscriptionCode: string,
    usedBy: string,
    remainingUses?: number,
  ) {
    const htmlContent = `
    <!DOCTYPE html>
    <html lang="fr">
    <body>
      <h2>Utilisation du Code - ${projectName}</h2>
      <p>Code: <b>${subscriptionCode}</b></p>
      <p>Utilisé par: ${usedBy}</p>
      <p>Date: ${format(new Date(), 'd MMMM yyyy à HH:mm', { locale: fr })}</p>
      ${remainingUses !== undefined ? `<p>Utilisations restantes: ${remainingUses}</p>` : ''}
    </body>
    </html>`;

    return this.sendEmail(email, `Utilisation du Code d'Abonnement - ${projectName}`, htmlContent);
  }
}