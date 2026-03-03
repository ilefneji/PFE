import { HttpStatus, Injectable, NestMiddleware } from '@nestjs/common';
import { ApiBearerAuth } from '@nestjs/swagger';
import { Request, Response, NextFunction } from 'express';
import * as jwt from 'jsonwebtoken';
import { UsersService } from './users/users.service';
const globalPermissions = {};
const projectPermissions = {};

// const globalPermissions =  {
//   "/activities" : {
//     "GET": "get_activities",
//     "POST": "post_activity",
//   },
//   "/activities/*" : {
//     "GET": "get_activity",
//     "delete": "delete_activity",
//     "PATCH": "get_activity",
//   },
//   "/projects" : {
//     // "GET": "get_projects",
//     "POST": "post_project",
//   },
//   "/projects/*" : {
//     "GET": "get_project",
//     "delete": "delete_project",
//     "PATCH": "get_project",
//   },
//   "/activity-projects" : {
//     "GET": "get_activity_projects",
//     "POST": "post_activity_project",
//   },
//   "/activity-projects/*" : {
//     "GET": "get_activity_project",
//     "delete": "delete_activity_project",
//     "PATCH": "get_activity_project",
//   },
//   "/activity-families" : {
//     "GET": "get_activity_families",
//     "POST": "post_activity_family",
//   },
//   "/activity-families/*" : {
//     "GET": "get_activity_family",
//     "delete": "delete_activity_family",
//     "PATCH": "get_activity_family",
//   },
//   "/controls" : {
//     "GET": "get_controls",
//     "POST": "post_control",
//   },
//   "/controls/*" : {
//     "GET": "get_control",
//     "delete": "delete_control",
//     "PATCH": "get_control",
//   },
//   "/control-activities" : {
//     "GET": "get_control_activities",
//     "POST": "post_control_activity",
//   },
//   "/control-activities/*" : {
//     "GET": "get_control_activity",
//     "delete": "delete_control_activity",
//     "PATCH": "get_control_activity",
//   },
//   "/roles" : {
//     "GET": "get_roles",
//     "POST": "post_role",
//   },
//   "/roles/*" : {
//     "GET": "get_role",
//     "delete": "delete_role",
//     "PATCH": "get_role",
//   },
//   "/permissions" : {
//     "GET": "get_permissions",
//     "POST": "post_permission",
//   },
//   "/permissions/*" : {
//     "GET": "get_permission",
//     "delete": "delete_permission",
//     "PATCH": "get_permission",
//   },
//   "/role-permissions" : {
//     "GET": "get_activity_projects",
//     "POST": "post_activity_project",
//   },
//   "/role-permissions/*" : {
//     "GET": "get_activity_project",
//     "delete": "delete_activity_project",
//     "PATCH": "get_activity_project",
//   },
//   "/user-project-roles" : {
//     "GET": "get_user_project_roles",
//     "POST": "post_user_project_role",
//   },
//   "/user-project-roles/*" : {
//     "GET": "get_user_project_role",
//     "delete": "delete_user_project_role",
//     "PATCH": "get_user_project_role",
//   },
//   "/user-project-permissions" : {
//     "GET": "get_user_project_permissions",
//     "POST": "post_user_project_permission",
//   },
//   "/user-project-permissions/*" : {
//     "GET": "get_user_project_permission",
//     "delete": "delete_user_project_permission",
//     "PATCH": "get_user_project_permission",
//   },
//   "/meets" : {
//     "GET": "get_meet",
//     "POST": "post_meet",
//   },
//   "/meets/*" : {
//     "GET": "get_meet",
//     "delete": "delete_meet",
//     "PATCH": "get_meet",
//   },
//   "/meet-items" : {
//     "GET": "get_meet_items",
//     "POST": "post_meet_item",
//   },
//   "/meet-items/*" : {
//     "GET": "get_meet_item",
//     "delete": "delete_meet_item",
//     "PATCH": "get_meet_item",
//   },
//   "/meet-files" : {
//     "GET": "get_meet_files",
//     "POST": "post_meet_file",
//   },
//   "/meet-files/*" : {
//     "GET": "get_meet_file",
//     "delete": "delete_meet_file",
//     "PATCH": "get_meet_file",
//   },
//   "/meet-users" : {
//     "GET": "get_meet_users",
//     "POST": "post_meet_user",
//   },
//   "/meet-users/*" : {
//     "GET": "get_meet_user",
//     "delete": "delete_meet_user",
//     "PATCH": "get_meet_user",
//   },
// }

// const projectPermissions =  {
//   "/projects/*" : {
//     "GET": "get_project",
//   },
//   "/activity-projects" : {
//     "GET": "get_activity_projects",
//     "POST": "post_activity_project",
//   },
//   "/activity-projects/*" : {
//     "GET": "get_activity_project",
//     "delete": "delete_activity_project",
//     "PATCH": "get_activity_project",
//   },
//   "/user-project-roles" : {
//     "GET": "get_user_project_roles",
//     "POST": "post_user_project_role",
//   },
//   "/user-project-roles/*" : {
//     "GET": "get_user_project_role",
//     "delete": "delete_user_project_role",
//     "PATCH": "get_user_project_role",
//   },
//   "/user-project-permissions" : {
//     "GET": "get_user_project_permissions",
//     "POST": "post_user_project_permission",
//   },
//   "/user-project-permissions/*" : {
//     "GET": "get_user_project_permission",
//     "delete": "delete_user_project_permission",
//     "PATCH": "get_user_project_permission",
//   },
// }
@Injectable()
@ApiBearerAuth('access-token')
export class AuthMiddleware implements NestMiddleware {
  constructor(private readonly usersService: UsersService) {}
  async use(req: Request, res: Response, next: NextFunction, ) {
    // Allow public access to file upload endpoint
    if (req.path === '/files/upload') {
      return next();
    }

    const token = req.headers.authorization?.replace('Bearer ', '');
    if (!token) {
      return res.status(HttpStatus.UNAUTHORIZED).json({ statusCode: HttpStatus.UNAUTHORIZED, message: 'No token provided' });
    }
    try {
      const decoded = jwt.verify(token, process.env.JWT_TOKEN) as { userId: string };
      req['userId'] = decoded.userId;
      if(
        projectPermissions[req.route.path] && 
        typeof projectPermissions[req.route.path] !== "undefined" &&  
        projectPermissions[req.route.path][req.method]
      ) {
        let projectId = 0;
        if(req.route.path === "/projects/*" && req.params['0']) {
          projectId = Number(req.params['0']);
        } else if(req.body.projectId) {
          projectId = req.body.projectId;
        } else if (Array.isArray(req.body) && req.body.find(el => el.projectId) ) {
          projectId = req.body.find(el => el.projectId).projectId;
        }
        let auth = await this.usersService.checkUserProjectPermission(Number(req['userId']), Number(projectId), projectPermissions[req.route.path][req.method])
        if(auth.status === "KO") { 
          return res.status(HttpStatus.FORBIDDEN).json({ statusCode: HttpStatus.FORBIDDEN, message: auth.message});
        }
      } else if(
        globalPermissions[req.route.path] && 
        typeof(globalPermissions[req.route.path]) !== "undefined" && 
        globalPermissions[req.route.path][req.method]
      ) {
        let auth = await this.usersService.checkUserPermission(Number(req['userId']), globalPermissions[req.route.path][req.method])
        if(auth.status === "KO") { 
          return res.status(HttpStatus.FORBIDDEN).json({ statusCode: HttpStatus.FORBIDDEN, message: auth.message});
        }
      }
      next();
    } catch (error) {
      return res.status(HttpStatus.UNAUTHORIZED).json({ statusCode: HttpStatus.UNAUTHORIZED, message: 'Invalid token' });
    }
  }
}