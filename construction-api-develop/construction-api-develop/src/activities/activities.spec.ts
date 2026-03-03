import { Test, TestingModule } from '@nestjs/testing';
import { ActivitiesController } from './activities.controller';
import { ActivitiesService } from './activities.service';
import { CreateActivityDto } from './dto/create-activity.dto';
import { PrismaService } from '../prisma/prisma.service';
import { UpdateActivityDto } from './dto/update-activity.dto';

describe('ActivitiesController', () => {
  let controller: ActivitiesController;
  let service: ActivitiesService;
  let prismaService: PrismaService;
  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [ActivitiesController],
      providers: [
        {
          provide: ActivitiesService,
          useValue: {
            createActivity: jest.fn(),
            findActivityById: jest.fn(),
            findAllActivities: jest.fn(),
            updateActivity: jest.fn(),
            deleteActivity: jest.fn(),
          },
        },
      ],
    }).compile();

    controller = module.get<ActivitiesController>(ActivitiesController);
    service = module.get<ActivitiesService>(ActivitiesService);
  });
  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
  describe('create', () => {
    it('should create a new activity', async () => {
      const createActivityDto: CreateActivityDto = {
        name: 'Activity Name',
        description: 'Activity Description',
        documentation: 'Activity Documentation',
        activityFamilyId: 1,
        controls: [1, 2, 3],
      };

      const createdActivity = { statusCode: 200, message: "Activity Created Successfully", id: 1};;
      jest.spyOn(service, 'create').mockResolvedValue(createdActivity);
      const result = await controller.create(createActivityDto);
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
    it('should update an existing activity', async () => {
      const updateActivityDto: UpdateActivityDto = {
        name: 'Updated Activity Name',
        description: 'Updated Activity Description',
        documentation: 'Updated Activity Documentation',
        activityFamilyId: 2,
        controls: [4, 5, 6],
      };
  
      const updatedActivity = { statusCode: 200, message: "Activity Updated Successfully", id: 1 };
      jest.spyOn(service, 'update').mockResolvedValue(updatedActivity);
  
      const result = await controller.update("1", updateActivityDto);
  
      expect(typeof result).toBe('object');
      expect(result).toHaveProperty('id');
      expect(result).toHaveProperty('status');
      expect(result).toHaveProperty('message');
      expect(typeof result.id).toBe('number');
      expect(typeof result.status).toBe('string');
      expect(typeof result.message).toBe('string');
      expect(result.status).toBe('OK');
      expect(result.message).toBe('Activity Updated Successfully');
    });
  });
  describe('findOne', () => {
    it('should find an activity by id with included entities', async () => {
      const mockActivityId = "1";
      const mockActivity = {
        id: 1,
        name: 'Activity Name',
        description: 'Activity Description',
        documentation: 'Activity Documentation',
        activityFamilyId: 1,
        activityFamily: null,
        controlActivities: [
          { id: 1, control: { id: 1, name: 'Control 1' } },
          { id: 2, control: { id: 2, name: 'Control 2' } },
        ],
      };
      jest.spyOn(prismaService.prismaClient.activity, 'findFirst').mockResolvedValue(mockActivity);
  
      const result = await controller.findOne(mockActivityId);
      expect(result).toBeDefined();
      expect(result.id).toBe(Number(mockActivityId));
      expect(result).toHaveProperty('id');
      expect(result).toHaveProperty('activityFamily');
      expect(result).toHaveProperty('controlActivities');
      expect(result).toHaveProperty('menuItems');
      expect(result).toHaveProperty('defectActivities');
      expect(result.controlActivities).toBeDefined();
      if (Array.isArray(result.controlActivities)) {
        expect(result.controlActivities.length).toBeGreaterThan(0);
        expect(result.controlActivities[0]).toHaveProperty('control');
        expect(result.controlActivities[0].control).toHaveProperty('id');
        expect(typeof result.controlActivities[0].control.id).toBe('number');
      }
    });
  });
  describe('findMany', () => {
    it('should find all activities with included entities', async () => {
      const mockActivities = [
        {
          id: 1,
          name: 'Activity 1',
          description: 'Activity 1 Description',
          documentation: 'Activity 1 Documentation',
          activityFamilyId: 1,
          activityFamily: null,
          controlActivities: [
            { id: 1, control: { id: 1, name: 'Control 1' } },
            { id: 2, control: { id: 2, name: 'Control 2' } },
          ],
          menuItems: [],
          defectActivities: [],
        },
        {
          id: 2,
          name: 'Activity 2',
          description: 'Activity 2 Description',
          documentation: 'Activity 2 Documentation',
          activityFamilyId: 1,
          activityFamily: null,
          controlActivities: [
            { id: 3, control: { id: 3, name: 'Control 3' } },
            { id: 4, control: { id: 4, name: 'Control 4' } },
          ],
          menuItems: [],
          defectActivities: [],
        },
      ];
      jest.spyOn(prismaService.prismaClient.activity, 'findMany').mockResolvedValue(mockActivities);
      const result = await controller.findAll();
      expect(result).toBeDefined();
      expect(Array.isArray(result)).toBeTruthy();
      expect(result.length).toBeGreaterThan(0);
      const firstActivity = result[0];
      expect(firstActivity).toHaveProperty('id');
      expect(firstActivity).toHaveProperty('activityFamily');
      expect(firstActivity).toHaveProperty('controlActivities');
      expect(firstActivity).toHaveProperty('menuItems');
      expect(firstActivity).toHaveProperty('defectActivities');
      expect(firstActivity.controlActivities).toBeDefined();
      if (Array.isArray(firstActivity.controlActivities)) {
        expect(firstActivity.controlActivities.length).toBeGreaterThan(0);
        expect(firstActivity.controlActivities[0]).toHaveProperty('control');
        expect(firstActivity.controlActivities[0].control).toHaveProperty('id');
        expect(typeof firstActivity.controlActivities[0].control.id).toBe('number');
      }
    });
  });
  describe('delete', () => {
    it('should remove a project and return an object with keys', async () => {
      const mockData = { statusCode: 200, message: "Activity Deleted Successfully", id: 1};;
      jest.spyOn(service, 'remove').mockResolvedValue(mockData);
      const result = await controller.remove("1");
      expect(typeof result).toBe('object');
      expect(result).toHaveProperty('id');
      expect(result).toHaveProperty('status');
      expect(result).toHaveProperty('message');
      expect(typeof result.id).toBe('number');
      expect(typeof result.status).toBe('string');
      expect(typeof result.message).toBe('string');
      expect(result.status).toBe('OK');
      expect(result.message).toBe('Activity Deleted Successfully');
    });
  });
});