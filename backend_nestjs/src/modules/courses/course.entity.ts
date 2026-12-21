import { Column, Entity } from 'typeorm';
import { BaseEntity } from '../../common/entities/base.entity.js';

export enum CourseLevel {
  A1 = 'a1',
  A2 = 'a2',
  B1 = 'b1',
  B2 = 'b2',
  C1 = 'c1',
  C2 = 'c2',
}

@Entity('courses')
export class Course extends BaseEntity {
  @Column()
  title: string;

  @Column({ type: 'text', nullable: true })
  description?: string;

  @Column({ type: 'enum', enum: CourseLevel, default: CourseLevel.A1 })
  level?: CourseLevel;

  @Column({ default: "en" })
  language?: string;

  @Column({ nullable: true })
  coverUrl?: string;

  @Column({ default: false })
  isPremium?: boolean;

  @Column({ default: false })
  isPublished?: boolean;
}
