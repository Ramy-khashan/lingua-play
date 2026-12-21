import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { LessonProgressController } from './lesson-progress.controller.js';
import { LessonProgress } from './lesson-progress.entity.js';
import { LessonProgressService } from './lesson-progress.service.js';

@Module({
  imports: [TypeOrmModule.forFeature([LessonProgress])],
  controllers: [LessonProgressController],
  providers: [LessonProgressService],
  exports: [LessonProgressService],
})
export class LessonProgressModule {}
