import { Column, Entity, JoinColumn, ManyToOne } from 'typeorm';
import { BaseEntity } from '../../common/entities/base.entity.js';
import type { Relation } from 'typeorm';
import { Course } from '../courses/course.entity.js';

@Entity('lessons')
export class Lesson extends BaseEntity {
  @ManyToOne(() => Course, { nullable: false, onDelete: 'CASCADE' })
  @JoinColumn({ name: 'courseId' })
  course: Relation<Course>;

  @Column({ type: 'uuid', nullable: false })
  courseId: string;

  @Column()
  title: string;

  @Column()
  videoUrl: string;

  @Column({ type: 'jsonb', nullable: true })
  subtitles?: unknown[];

  @Column({ type: 'int', nullable: true })
  durationSec?: number;

  @Column({ type: 'int', default: 0 })
  sortOrder?: number;
}
