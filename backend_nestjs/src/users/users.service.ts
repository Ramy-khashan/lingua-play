import { ConflictException, Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import bcrypt from 'bcryptjs';
import { Repository } from 'typeorm';
import { BaseCrudService } from '../common/crud/base-crud.service.js';
import { Role } from './role.enum.js';
import { User } from './user.entity.js';

@Injectable()
export class UsersService extends BaseCrudService<User> {
  protected override searchFields = ['fullName', 'email', 'phone'];

  constructor(@InjectRepository(User) repo: Repository<User>) {
    super(repo);
  }

  findByEmailWithPassword(email: string) {
    return this.repo
      .createQueryBuilder('u')
      .addSelect('u.passwordHash')
      .where('LOWER(u.email) = LOWER(:email)', { email })
      .getOne();
  }

  async register(data: { fullName: string; email: string; password: string; phone?: string; role?: Role }) {
    if (await this.repo.exists({ where: { email: data.email.toLowerCase() } })) {
      throw new ConflictException('Email is already registered');
    }
    const user = await this.repo.save(
      this.repo.create({
        fullName: data.fullName,
        email: data.email.toLowerCase(),
        phone: data.phone,
        role: data.role ?? Role.STUDENT,
        passwordHash: await bcrypt.hash(data.password, 10),
      }),
    );
    return this.findOne(user.id);
  }
}
