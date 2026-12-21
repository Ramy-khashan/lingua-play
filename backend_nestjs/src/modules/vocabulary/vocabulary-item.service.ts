import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { BaseCrudService } from '../../common/crud/base-crud.service.js';
import { VocabularyItem } from './vocabulary-item.entity.js';

@Injectable()
export class VocabularyItemService extends BaseCrudService<VocabularyItem> {
  protected override searchFields = ["word"];
  protected override relations = { lesson: true };

  constructor(@InjectRepository(VocabularyItem) repo: Repository<VocabularyItem>) {
    super(repo);
  }
}
