import { Column, Entity, JoinColumn, ManyToOne } from 'typeorm';
import { BaseEntity } from '../../common/entities/base.entity.js';
import type { Relation } from 'typeorm';
import { Lesson } from '../lessons/lesson.entity.js';
import { User } from '../../users/user.entity.js';

@Entity('lesson_progress')
export class LessonProgress extends BaseEntity {
  @ManyToOne(() => User, { nullable: false, onDelete: 'CASCADE' })
  @JoinColumn({ name: 'studentId' })
  student: Relation<User>;

  @Column({ type: 'uuid', nullable: false })
  studentId: string;

  @ManyToOne(() => Lesson, { nullable: false, onDelete: 'CASCADE' })
  @JoinColumn({ name: 'lessonId' })
  lesson: Relation<Lesson>;

  @Column({ type: 'uuid', nullable: false })
  lessonId: string;

  @Column({ type: 'int', default: 0 })
  watchedSec?: number;

  @Column({ default: false })
  completed?: boolean;

  @Column({ type: 'jsonb', nullable: true })
  savedWords?: unknown[];
}
