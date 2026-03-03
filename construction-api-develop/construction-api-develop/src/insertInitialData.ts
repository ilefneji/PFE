import { PrismaClient } from '@prisma/client';
import * as fs from 'fs';
import { MailService } from './mail/mail.service';
import * as dotenv from 'dotenv';

dotenv.config();

const prisma = new PrismaClient();
const tasksJson = JSON.parse(fs.readFileSync('./assets/tasks.json', 'utf-8'));

// Create a MailService instance
const mailService = new MailService();

// Function to insert initial data
export async function insertInitialData(): Promise<void> {
    try {
        for (const taskJson of tasksJson) {
            const task = await prisma.task.upsert({
                where: { name: taskJson.task.name },
                update: {},
                create: {
                    name: taskJson.task.name,
                    description: taskJson.task.description,
                },
            });
            console.log(`Tâche traitée : ${task.name}`);

            const taskControls = taskJson.task.taskControls;
            if (taskControls && taskControls.length > 0) {
                await insertTaskControls(task.id, taskControls);
            } else {
                console.log(`Aucun contrôle de tâche trouvé pour la tâche : ${task.name}`);
            }
        }

        // Send success email after processing
       // await sendSuccessEmail();
    } catch (error) {
        console.error(`Erreur lors de l'insertion des données : ${(error as Error).message}`);
      //  await sendErrorEmail(); // Send error email on failure
    } finally {
        await prisma.$disconnect();
    }
}

// Function to insert task controls
async function insertTaskControls(taskId: number, controls: { name: string, description: string, referencePath: string }[]): Promise<void> {
    for (const control of controls) {
        const taskControl = await prisma.taskControl.upsert({
            where: { name: control.name },
            update: {},
            create: {
                name: control.name,
                description: control.description,
                referencePath: control.referencePath,
                taskId: taskId,
            },
        });
        console.log(`Contrôle de tâche traité : ${taskControl.name}`);
    }
}

// Function to send success email in French
async function sendSuccessEmail(): Promise<void> {
    const emailHtml = `
    <html>
      <body>
        <div style="max-width: 600px; margin: 0 auto; padding: 20px; background-color: #eaf3f8; border-radius: 8px;">
          <h2 style="color: #4CAF50;">Insertion des données réussie</h2>
          <p>Toutes les tâches et les contrôles de tâches ont été insérés avec succès dans la base de données.</p>
        </div>
      </body>
    </html>
    `;

    try {
        await mailService.sendEmail(
            process.env.ERROR_EMAIL,
            'Insertion des données réussie',
            emailHtml
        );
        console.log('Email de succès envoyé avec succès.');
    } catch (error) {
        console.error("Échec de l'envoi de l'email de succès :", error);
    }
}

// Function to send error email in French
async function sendErrorEmail(): Promise<void> {
    const emailHtml = `
    <html>
      <body>
        <div style="max-width: 600px; margin: 0 auto; padding: 20px; background-color: #f4f4f4; border-radius: 8px;">
          <h2 style="color: #d9534f;">Notification de Problème Backend</h2>
          <p>Nous avons détecté un problème lors de l'insertion des données dans le système backend. Notre équipe a été notifiée et enquête actuellement sur ce problème.</p>
          <p>Merci pour votre patience.</p>
          <div style="font-size: 12px; color: #999; text-align: center; margin-top: 20px;">
            <p>Ceci est un message automatique. Merci de ne pas répondre à cet email.</p>
          </div>
        </div>
      </body>
    </html>
    `;

    try {
        await mailService.sendEmail(
            process.env.ERROR_EMAIL,
            'Notification de Problème Backend',
            emailHtml
        );
        console.log("Email d'erreur envoyé avec succès.");
    } catch (error) {
        console.error("Échec de l'envoi de l'email d'erreur :", error);
    }
}
