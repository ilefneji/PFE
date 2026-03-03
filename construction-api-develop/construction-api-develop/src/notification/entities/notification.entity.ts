export class Notification {
  id: number;
  userId: number;
  entityId?: number;
  entity: string;
  message: string;
  createdAt: Date;
  read: boolean;
  status: string; // Can be "accepted", "rejected", or "pending"
}
