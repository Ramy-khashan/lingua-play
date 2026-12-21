import { Column, Entity, JoinColumn, ManyToOne } from 'typeorm';
import { BaseEntity } from '../../common/entities/base.entity.js';
import type { Relation } from 'typeorm';
import { Lesson } from '../lessons/lesson.entity.js';

@Entity('vocabulary_items')
export class VocabularyItem extends BaseEntity {
  @ManyToOne(() => Lesson, { nullable: true, onDelete: 'SET NULL' })
  @JoinColumn({ name: 'lessonId' })
  lesson?: Relation<Lesson>;

  @Column({ type: 'uuid', nullable: true })
  lessonId?: string;

  @Column()
  word: string;

  @Column()
  meaningAr: string;

  @Column({ type: 'text', nullable: true })
  example?: string;

  @Column({ nullable: true })
  audioUrl?: string;
}
