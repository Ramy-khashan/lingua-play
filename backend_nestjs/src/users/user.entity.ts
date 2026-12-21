import { Column, Entity } from 'typeorm';
import { BaseEntity } from '../common/entities/base.entity.js';
import { Role } from './role.enum.js';

@Entity('users')
export class User extends BaseEntity {
  @Column()
  fullName: string;

  @Column({ unique: true })
  email: string;

  @Column({ nullable: true })
  phone?: string;

  @Column({ select: false })
  passwordHash: string;

  @Column({ type: 'enum', enum: Role, default: Role.STUDENT })
  role: Role;

  @Column({ default: true })
  isActive: boolean;

  @Column({ default: 'en' })
  locale: string;
}
