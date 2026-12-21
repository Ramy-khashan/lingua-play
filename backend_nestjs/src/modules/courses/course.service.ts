import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { BaseCrudService } from '../../common/crud/base-crud.service.js';
import { Course } from './course.entity.js';

@Injectable()
export class CourseService extends BaseCrudService<Course> {
  protected override searchFields = ["title"];

  constructor(@InjectRepository(Course) repo: Repository<Course>) {
    super(repo);
  }
}
