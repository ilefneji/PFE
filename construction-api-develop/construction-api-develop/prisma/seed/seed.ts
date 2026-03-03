import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

const listOfPermissions = [{
  name: "Lire lots",
  slug: "lot_read"
}, {
  name: "Créer lots",
  slug: "lot_create"
}, {
  name: "Mettre à jour lots",
  slug: "lot_update"
}, {
  name: "Supprimer lots",
  slug: "lot_delete"
}, {
  name: "Lire plans",
  slug: "plans_read"
}, {
  name: "Créer plans",
  slug: "plans_create"
}, {
  name: "Mettre à jour plans",
  slug: "plans_update"
}, {
  name: "Supprimer plans",
  slug: "plans_delete"
}, {
  name: "Lire activités",
  slug: "activity_read"
}, {
  name: "Créer activités",
  slug: "activity_create"
}, {
  name: "Mettre à jour activités",
  slug: "activity_update"
}, {
  name: "Supprimer activités",
  slug: "activity_delete"
}, {
  name: "Lire tâches",
  slug: "tasks_read"
}, {
  name: "Créer tâches",
  slug: "tasks_create"
}, {
  name: "Mettre à jour tâches",
  slug: "tasks_update"
}, {
  name: "Supprimer tâches",
  slug: "tasks_delete"
}, {
  name: "Lire contrôles",
  slug: "control_read"
}, {
  name: "Créer contrôles",
  slug: "control_create"
}, {
  name: "Mettre à jour contrôles",
  slug: "control_update"
}, {
  name: "Supprimer contrôles",
  slug: "control_delete"
}, {
  name: "Lire gestion utilisateurs",
  slug: "user_management_read"
}, {
  name: "Créer gestion utilisateurs",
  slug: "user_management_create"
}, {
  name: "Mettre à jour gestion utilisateurs",
  slug: "user_management_update"
}, {
  name: "Supprimer gestion utilisateurs",
  slug: "user_management_delete"
}]
 

async function main() {

  for (const permission of listOfPermissions) {
    await prisma.permission.upsert({
      where: { slug: permission.slug },
      update: permission,
      create: permission,
    });
    console.log(`Permission processed: ${permission.name}`);
  }
}

main()
  .catch((e) => {
    throw e;
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
