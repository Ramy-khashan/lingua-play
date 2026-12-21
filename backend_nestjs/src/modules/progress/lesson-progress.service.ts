import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { BaseCrudService } from '../../common/crud/base-crud.service.js';
import { LessonProgress } from './lesson-progress.entity.js';

@Injectable()
export class LessonProgressService extends BaseCrudService<LessonProgress> {
  protected override relations = { lesson: true };

  constructor(@InjectRepository(LessonProgress) repo: Repository<LessonProgress>) {
    super(repo);
  }
}
