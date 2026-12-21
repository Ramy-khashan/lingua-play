import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { BaseCrudService } from '../../common/crud/base-crud.service.js';
import { Subscription } from './subscription.entity.js';

@Injectable()
export class SubscriptionService extends BaseCrudService<Subscription> {

  constructor(@InjectRepository(Subscription) repo: Repository<Subscription>) {
    super(repo);
  }
}
