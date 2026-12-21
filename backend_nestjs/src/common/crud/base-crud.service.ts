import { NotFoundException } from '@nestjs/common';
import { DeepPartial, FindOptionsRelations, FindOptionsWhere, ILike, ObjectLiteral, Repository } from 'typeorm';
import { Paginated, PaginationDto } from '../dto/pagination.dto.js';

/**
 * Generic CRUD logic shared by the domain modules.
 * Override methods in a concrete service when a resource needs custom behaviour.
 */
export abstract class BaseCrudService<T extends ObjectLiteral & { id: string }> {
  /** Columns matched by the `search` query parameter. */
  protected searchFields: string[] = [];
  /** Relations loaded with every read. */
  protected relations: FindOptionsRelations<T> = {};

  protected constructor(protected readonly repo: Repository<T>) {}

  async findAll(query: PaginationDto, scope: FindOptionsWhere<T> = {}): Promise<Paginated<T>> {
    const { page, limit, search } = query;
    const where: FindOptionsWhere<T>[] | FindOptionsWhere<T> =
      search && this.searchFields.length
        ? this.searchFields.map((f) => ({ ...scope, [f]: ILike(`%${search}%`) }) as FindOptionsWhere<T>)
        : scope;
    const [data, total] = await this.repo.findAndCount({
      where,
      relations: this.relations,
      order: { createdAt: 'DESC' } as never,
      skip: (page - 1) * limit,
      take: limit,
    });
    return { data, total, page, limit };
  }

  async findOne(id: string, scope: FindOptionsWhere<T> = {}): Promise<T> {
    const entity = await this.repo.findOne({
      where: { ...scope, id } as FindOptionsWhere<T>,
      relations: this.relations,
    });
    if (!entity) throw new NotFoundException(`${this.repo.metadata.name} ${id} not found`);
    return entity;
  }

  async create(dto: DeepPartial<T>): Promise<T> {
    return this.repo.save(this.repo.create(dto));
  }

  async update(id: string, dto: DeepPartial<T>, scope: FindOptionsWhere<T> = {}): Promise<T> {
    const entity = await this.findOne(id, scope);
    return this.repo.save(this.repo.merge(entity, dto));
  }

  async remove(id: string, scope: FindOptionsWhere<T> = {}): Promise<void> {
    const entity = await this.findOne(id, scope);
    await this.repo.remove(entity);
  }

  count(scope: FindOptionsWhere<T> = {}): Promise<number> {
    return this.repo.count({ where: scope });
  }
}
