import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { BaseCrudService } from '../../common/crud/base-crud.service.js';
import { Lesson } from './lesson.entity.js';

@Injectable()
export class LessonService extends BaseCrudService<Lesson> {
  protected override searchFields = ["title"];
  protected override relations = { course: true };

  constructor(@InjectRepository(Lesson) repo: Repository<Lesson>) {
    super(repo);
  }
}
