import { CourseModule } from './courses/course.module.js';
import { LessonModule } from './lessons/lesson.module.js';
import { VocabularyItemModule } from './vocabulary/vocabulary-item.module.js';
import { LessonProgressModule } from './progress/lesson-progress.module.js';
import { SubscriptionModule } from './subscriptions/subscription.module.js';

export const DOMAIN_MODULES = [
  CourseModule,
  LessonModule,
  VocabularyItemModule,
  LessonProgressModule,
  SubscriptionModule,
];
