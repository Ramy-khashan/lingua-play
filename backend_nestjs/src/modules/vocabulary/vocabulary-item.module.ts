import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { VocabularyItemController } from './vocabulary-item.controller.js';
import { VocabularyItem } from './vocabulary-item.entity.js';
import { VocabularyItemService } from './vocabulary-item.service.js';

@Module({
  imports: [TypeOrmModule.forFeature([VocabularyItem])],
  controllers: [VocabularyItemController],
  providers: [VocabularyItemService],
  exports: [VocabularyItemService],
})
export class VocabularyItemModule {}
