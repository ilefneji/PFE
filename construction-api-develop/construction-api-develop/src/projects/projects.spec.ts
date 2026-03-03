import { Test, TestingModule } from '@nestjs/testing';
import { ProjectsController } from './projects.controller';
import { ProjectsService } from './projects.service';
import { PrismaService } from '../prisma/prisma.service';

describe('ProjectsController', () => {
  let controller: ProjectsController;
  let service: ProjectsService;
  let prismaService: PrismaService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [ProjectsController],
      providers: [ProjectsService, PrismaService],
    }).compile();

    controller = module.get<ProjectsController>(ProjectsController);
    service = module.get<ProjectsService>(ProjectsService);
    prismaService = module.get<PrismaService>(PrismaService);

  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });

  describe('findMany', () => {
    it('findMany should return a list of projects with included entities', async () => {
      const mockProjects = [
        {
          id: 1,
          name: 'Project 1',
          description: 'Description 1',
          color: 'color 1',
          startDate: null,
          endDate: null,
          budget: 100,
          localisation: 'Location 1',
          delai: 100,
          delai_unity: "delai_unity",
          imageId: null,
          parentId: null,
          activityProjects: [{ id: 1, activity: { id: 1, name: 'Activity 1' } }],
          userProjectPermissions: [{ id: 1, user: { id: 1, firstname: 'John', lastname: 'Doe' }, permission: { id: 1, name: 'Permission 1', slug: 'permission-1' } }],
          userProjectRoles: [{ id: 1, user: { id: 1, firstname: 'Jane', lastname: 'Smith' }, role: { id: 1, name: 'Role 1', slug: 'role-1' } }],
        },
        {
          id: 2,
          name: 'Project 2',
          description: 'Description 2',
          color: 'Description 2',
          startDate: null,
          endDate: null,
          budget: 200,
          localisation: 'Location 2',
          delai: 200,
          delai_unity: "delai_unity",
          imageId: null,
          parentId: null,
          activityProjects: [{ id: 2, activity: { id: 2, name: 'Activity 2' } }],
          userProjectPermissions: [{ id: 2, user: { id: 2, firstname: 'Jane', lastname: 'Smith' }, permission: { id: 2, name: 'Permission 2', slug: 'permission-2' } }],
          userProjectRoles: [{ id: 2, user: { id: 2, firstname: 'John', lastname: 'Doe' }, role: { id: 2, name: 'Role 2', slug: 'role-2' } }],
        },
      ];
  
      jest.spyOn(prismaService.prismaClient.project, 'findMany').mockResolvedValue(mockProjects);
      const result = await controller.findAll(1);
  
      expect(result).toBeDefined();
      expect(Array.isArray(result)).toBe(true);
      expect(result.length).toBe(2);
  
      result.forEach((project) => {
        expect(project).toHaveProperty('id');
        expect(project).toHaveProperty('name');
        expect(project).toHaveProperty('description');
        expect(project).toHaveProperty('startDate');
        expect(project).toHaveProperty('endDate');
        expect(project).toHaveProperty('budget');
        expect(project).toHaveProperty('localisation');
        expect(project).toHaveProperty('delai_unity');
        expect(project).toHaveProperty('delai');
        expect(project).toHaveProperty('imageId');
        expect(project).toHaveProperty('parentId');
        expect(project).toHaveProperty('activityProjects');
        expect(project).toHaveProperty('userProjectPermissions');
        expect(project).toHaveProperty('userProjectRoles');
      });
    });
  });
  // describe('findOne', () => {
  //   it('findOne should return a project with included entities', async () => {
  //     const mockProjectId = "1";
  //     const mockProject = {
  //       id: 1,
  //       "name": "string",
  //       "description": "string",
  //       "startDate": null,
  //       "endDate": null,
  //       "color": "100",
  //       "budget": 100,
  //       "localisation": "string",
  //       "delai": 100,
  //       "imageId": null,
  //       "parentId": null,
  //       activityProjects: [{ id: 1, activity: { id: 1, name: 'Activity 1' } }],
  //       userProjectPermissions: [{ id: 1, user: { id: 1, firstname: 'John', lastname: 'Doe' }, permission: { id: 1, name: 'Permission 1', slug: 'permission-1' } }],
  //       userProjectRoles: [{ id: 1, user: { id: 1, firstname: 'Jane', lastname: 'Smith' }, role: { id: 1, name: 'Role 1', slug: 'role-1' } }],
  //     };
  //     jest.spyOn(prismaService.prismaClient.project, 'findFirst').mockResolvedValue(mockProject);
  //     const result = await controller.findOne(mockProjectId);

  //     expect(result).toBeDefined();
  //     expect(result.id).toBe(Number(mockProjectId));
  //     expect(result).toHaveProperty('id');
  //     expect(result).toHaveProperty('activityProjects');
  //     expect(result).toHaveProperty('userProjectPermissions');
  //     expect(result).toHaveProperty('userProjectRoles');
    
  //     expect(result.activityProjects).toBeDefined();
  //     if (Array.isArray(result.activityProjects)) {
  //       expect(result.activityProjects.length).toBeGreaterThan(0);
  //       expect(result.activityProjects[0].activity.id).toBe(1);
  //       expect(result.activityProjects[0]).toHaveProperty('activity');
  //       expect(result.activityProjects[0].activity).toHaveProperty('id');
  //       expect(typeof result.activityProjects[0].activity.id).toBe('number');
  //     }
    
  //     expect(result.userProjectPermissions).toBeDefined();
  //     if (Array.isArray(result.userProjectPermissions)) {
  //       expect(result.userProjectPermissions.length).toBeGreaterThan(0);
  //       expect(result.userProjectPermissions.length).toBeGreaterThan(0);
  //       expect(result.userProjectPermissions[0]).toHaveProperty('user');
  //       expect(result.userProjectPermissions[0].user).toHaveProperty('id');
  //       expect(typeof result.userProjectPermissions[0].user.id).toBe('number');
  //       expect(result.userProjectPermissions[0].user.id).toBe(1);
  //       expect(result.userProjectPermissions[0]).toHaveProperty('permission');
  //       expect(result.userProjectPermissions[0].permission).toHaveProperty('id');
  //       expect(typeof result.userProjectPermissions[0].permission.id).toBe('number');
  //       expect(result.userProjectPermissions[0].permission.id).toBe(1);
  //     }

  //     expect(result.userProjectRoles).toBeDefined();
  //     if (Array.isArray(result.userProjectRoles)) {
  //       expect(result.userProjectRoles.length).toBeGreaterThan(0);
  //       expect(result.userProjectRoles.length).toBeGreaterThan(0);
  //       expect(result.userProjectRoles[0]).toHaveProperty('user');
  //       expect(result.userProjectRoles[0].user).toHaveProperty('id');
  //       expect(typeof result.userProjectRoles[0].user.id).toBe('number');
  //       expect(result.userProjectRoles[0].user.id).toBe(1);
  //       expect(result.userProjectRoles[0]).toHaveProperty('role');
  //       expect(result.userProjectRoles[0].role).toHaveProperty('id');
  //       expect(result.userProjectRoles[0].role.id).toBe(1);
  //       expect(typeof result.userProjectRoles[0].role.id).toBe('number');
  //     }

  //   });
  // });
  describe('create', () => {
    it('should create a project and return an object with keys', async () => {
      const createProjectDto = {
        "name": "string",
        "description": "string",
        "startDate": null,
        "endDate": null,
        "budget": 100,
        "color": "string",
        "localisation": "string",
        "delai": 100,
        "delai_unity": "delai_unity",
        "imageId": null,
        "parentId": null,
        "activityProjects": [],
        "userProjectPermissions": [],
        "userProjectRoles": []
      };
      const req = { userId: 4 };
      const mockData = { statusCode: 200, message: "Project Created Successfully", id: 1};;
      jest.spyOn(service, 'create').mockResolvedValue(mockData);

      const result = await controller.create(createProjectDto, req);
      expect(typeof result).toBe('object');
      expect(result).toHaveProperty('id');
      expect(result).toHaveProperty('status');
      expect(result).toHaveProperty('message');
      expect(typeof result.id).toBe('number');
      expect(typeof result.status).toBe('string');
      expect(typeof result.message).toBe('string');
      expect(result.status).toBe('OK');
      expect(result.message).toBe('Project Created Successfully');

    });
  });
  describe('update', () => {
    it('should update a project and return an object with keys', async () => {
      const updateProjectDto = {
        "name": "string",
        "description": "string",
        "startDate": null,
        "endDate": null,
        "budget": 100,
        "color": "string",
        "localisation": "string",
        "delai": 100,
        "delai_unity": "delai_unity",
        "imageId": null,
        "parentId": null,
        "activityProjects": [],
        "userProjectPermissions": [],
        "userProjectRoles": []
      };
      const req = { userId: 4 };
      const mockData = { statusCode: 200, message: "Project Updated Successfully", id: 1};;
      jest.spyOn(service, 'update').mockResolvedValue(mockData);
      const result = await controller.update("1", updateProjectDto, req);
      expect(typeof result).toBe('object');
      expect(result).toHaveProperty('id');
      expect(result).toHaveProperty('status');
      expect(result).toHaveProperty('message');
      expect(typeof result.id).toBe('number');
      expect(typeof result.status).toBe('string');
      expect(typeof result.message).toBe('string');
      expect(result.status).toBe('OK');
      expect(result.message).toBe('Project Updated Successfully');
    });
  });
  describe('delete', () => {
    it('should remove a project and return an object with keys', async () => {
      const mockData = { statusCode: 200, message: "Project Deleted Successfully", id: 1};;
      const req = { userId: 4 };
      jest.spyOn(service, 'remove').mockResolvedValue(mockData);
      const result = await controller.remove("1", req);
      expect(typeof result).toBe('object');
      expect(result).toHaveProperty('id');
      expect(result).toHaveProperty('status');
      expect(result).toHaveProperty('message');
      expect(typeof result.id).toBe('number');
      expect(typeof result.status).toBe('string');
      expect(typeof result.message).toBe('string');
      expect(result.status).toBe('OK');
      expect(result.message).toBe('Project Deleted Successfully');
    });
  });
});