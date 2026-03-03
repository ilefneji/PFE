import { Module, NestModule, MiddlewareConsumer, RequestMethod } from '@nestjs/common';
import { ScheduleModule } from '@nestjs/schedule';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { UsersModule } from './users/users.module';
import { PrismaModule } from './prisma/prisma.module';
import { AuthMiddleware } from './auth.middleware';
import { ProjectsModule } from './projects/projects.module';
import { ActivitiesModule } from './activities/activities.module';
import { ActivityProjectsModule } from './activity-projects/activity-projects.module';
import { UserProjectPermissionsModule } from './user-project-permissions/user-project-permissions.module';
import { ActivityFamiliesModule } from './activity-families/activity-families.module';
import { PermissionsModule } from './permissions/permissions.module';
import { FilesModule } from './files/files.module';
import { ServeStaticModule } from '@nestjs/serve-static';
import { join } from 'path';
// UsersController is registered via UsersModule
import { PlanningsModule } from './plannings/plannings.module';
import { OrganizationsModule } from './organizations/organizations.module';
import { SubscriptionsModule } from './subscriptions/subscriptions.module';
import { EventsModule } from './events/events.module';
import { EventUsersModule } from './event-users/event-users.module';
import { EventSectionsModule } from './event-sections/event-sections.module';
import { EventFilesModule } from './event-files/event-files.module';
import { EventItemsModule } from './event-items/event-items.module';
import { EventSectionFilesModule } from './event-section-files/event-section-files.module';
import { DefectsModule } from './defects/defects.module';
import { TasksModule } from './tasks/tasks.module';
import { UserProjectsModule } from './user-projects/user-projects.module';
import { EventActivityModule } from './event-activity/event-activity.module';
import { WinstonModule } from 'nest-winston';
import { TaskControlModule } from './task-control/task-control.module';
import { ActivityTaskControlStatusModule } from './activity-task-control-status/activity-task-control-status.module';
import { ActivityUserModule } from './activity-user/activity-user.module';
import { PvModule } from './pv/pv.module';
import { PvuserModule } from './pvuser/pvuser.module';
import { NotificationModule } from './notification/notification.module';
import { FolderModule } from './folder/folder.module';
import { ReserveModule } from './reserve/reserve.module';
import { MailModule } from './mail/mail.module';
import { WinstonLoggerModule } from './winston-logger/winston-logger.module';
import { ZoneModule } from './zone/zone.module';
import { FirebaseModule } from './firebase/firebase.module';
import { ObjectionModule } from './objection/objection.module';
import { UserSubscriptionModule } from './user-subscription/user-subscription.module';
import { ConfigModule } from './config/config.module';
import { PaymentHistoryModule } from './payment-history/payment-history.module';
import { PvCommentModule } from './pv-comment/pv-comment.module';
import { CommentModule } from './comment/comment.module';
import { PvcommentuserModule } from './pvcommentuser/pvcommentuser.module';
import { JournalChantierModule } from './journal-chantier/journal-chantier.module';
import { LotsModule } from './lots/lots.module';
import { JwtStrategy } from './auth/jwt.strategy';

// Remove this duplicate/incorrect @Module block and providers array, as the actual module definition is below.
@Module({
  imports: [
    ScheduleModule.forRoot(),
    ServeStaticModule.forRoot({
      rootPath: join(__dirname, '..', '../uploads'),
      serveRoot: '/uploads',
    }),
    UsersModule,
    PrismaModule,
    ProjectsModule,
    ActivitiesModule,
    ActivityProjectsModule,
    UserProjectPermissionsModule,
    ActivityFamiliesModule,
    PermissionsModule,
    FilesModule,
    PlanningsModule,
    OrganizationsModule,
    SubscriptionsModule,
    EventsModule,
    EventUsersModule,
    EventSectionsModule,
    EventFilesModule,
    EventItemsModule,
    EventSectionFilesModule,
    DefectsModule,
    TasksModule,
    UserProjectsModule,
    EventActivityModule,
    TaskControlModule,
    ActivityTaskControlStatusModule,
    ActivityUserModule,
    PvModule,
    PvuserModule,
    NotificationModule,
    FolderModule,
    ReserveModule,
    MailModule,
    WinstonLoggerModule,
    ZoneModule,
    FirebaseModule,
    ObjectionModule,
    UserSubscriptionModule,
    ConfigModule,
    PaymentHistoryModule,
    PvCommentModule,
    CommentModule,
    PvcommentuserModule,
    JournalChantierModule,
    LotsModule,
  ],
  controllers: [AppController],
  providers: [AppService, JwtStrategy],
})
export class AppModule implements NestModule {
  configure(consumer: MiddlewareConsumer) {
    consumer
      .apply(AuthMiddleware)
      .forRoutes(
        { path: 'users', method: RequestMethod.ALL },
        { path: 'users/get-me', method: RequestMethod.ALL },
        { path: 'users/update-user', method: RequestMethod.ALL },
        { path: 'activities', method: RequestMethod.ALL },
        { path: 'activities/*', method: RequestMethod.ALL },
        { path: 'projects', method: RequestMethod.ALL },
        { path: 'projects/*', method: RequestMethod.ALL },
        { path: 'activity-projects/*', method: RequestMethod.ALL },
        { path: 'activity-projects', method: RequestMethod.ALL },
        { path: 'activity-families/*', method: RequestMethod.ALL },
        { path: 'activity-families', method: RequestMethod.ALL },
        { path: 'controls/*', method: RequestMethod.ALL },
        { path: 'controls', method: RequestMethod.ALL },
        { path: 'control-activities/*', method: RequestMethod.ALL },
        { path: 'control-activities', method: RequestMethod.ALL },
        { path: 'roles/*', method: RequestMethod.ALL },
        { path: 'roles', method: RequestMethod.ALL },
        { path: 'permissions/*', method: RequestMethod.ALL },
        { path: 'permissions', method: RequestMethod.ALL },
        { path: 'role-permissions/*', method: RequestMethod.ALL },
        { path: 'role-permissions', method: RequestMethod.ALL },
        { path: 'user-project-roles/*', method: RequestMethod.ALL },
        { path: 'user-project-roles', method: RequestMethod.ALL },
        { path: 'user-project-permissions/*', method: RequestMethod.ALL },
        { path: 'user-project-permissions', method: RequestMethod.ALL },
        { path: 'meet-files/*', method: RequestMethod.ALL },
        { path: 'meet-files', method: RequestMethod.ALL },
        { path: 'meet-items/*', method: RequestMethod.ALL },
        { path: 'meet-items', method: RequestMethod.ALL },
        { path: 'meet-users/*', method: RequestMethod.ALL },
        { path: 'meet-users', method: RequestMethod.ALL },
        { path: 'meets/*', method: RequestMethod.ALL },
        { path: 'meets', method: RequestMethod.ALL },
        { path: 'files', method: RequestMethod.ALL },
        { path: 'files/*', method: RequestMethod.ALL },
        { path: 'plannings', method: RequestMethod.ALL },
        { path: 'plannings/*', method: RequestMethod.ALL },
        { path: 'subscriptions', method: RequestMethod.ALL },
        { path: 'subscriptions/*', method: RequestMethod.ALL }
      );
  }
}
