import { Column, Entity, JoinColumn, ManyToOne } from 'typeorm';
import { BaseEntity } from '../../common/entities/base.entity.js';
import type { Relation } from 'typeorm';
import { User } from '../../users/user.entity.js';

export enum SubscriptionPlan {
  FREE = 'free',
  PREMIUM = 'premium',
}

@Entity('subscriptions')
export class Subscription extends BaseEntity {
  @ManyToOne(() => User, { nullable: false, onDelete: 'CASCADE' })
  @JoinColumn({ name: 'studentId' })
  student: Relation<User>;

  @Column({ type: 'uuid', nullable: false })
  studentId: string;

  @Column({ type: 'enum', enum: SubscriptionPlan, default: SubscriptionPlan.FREE })
  plan?: SubscriptionPlan;

  @Column({ type: 'timestamptz' })
  startsAt: Date;

  @Column({ type: 'timestamptz', nullable: true })
  endsAt?: Date;

  @Column({ default: true })
  isActive?: boolean;
}
