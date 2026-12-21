import { Injectable, OnModuleInit, UnauthorizedException, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import bcrypt from 'bcryptjs';
import { Role } from '../users/role.enum.js';
import { User } from '../users/user.entity.js';
import { UsersService } from '../users/users.service.js';
import { LoginDto, RegisterDto } from './dto/auth.dto.js';
import { JwtPayload } from './jwt-payload.js';

@Injectable()
export class AuthService implements OnModuleInit {
  private readonly logger = new Logger(AuthService.name);

  constructor(
    private readonly users: UsersService,
    private readonly jwt: JwtService,
    private readonly config: ConfigService,
  ) {}

  /** Creates the first admin from ADMIN_EMAIL / ADMIN_PASSWORD when no admin exists. */
  async onModuleInit() {
    const email = this.config.get<string>('ADMIN_EMAIL');
    const password = this.config.get<string>('ADMIN_PASSWORD');
    if (!email || !password) return;
    if (await this.users.findByEmailWithPassword(email)) return;
    await this.users.register({ fullName: 'Admin', email, password, role: Role.ADMIN });
    this.logger.log(`Seeded admin user ${email}`);
  }

  async register(dto: RegisterDto) {
    const user = await this.users.register(dto);
    return this.issue(user);
  }

  async login(dto: LoginDto) {
    const user = await this.users.findByEmailWithPassword(dto.email);
    if (!user || !user.isActive || !(await bcrypt.compare(dto.password, user.passwordHash))) {
      throw new UnauthorizedException('Invalid email or password');
    }
    return this.issue(user);
  }

  private async issue(user: User) {
    const payload: JwtPayload = { sub: user.id, email: user.email, role: user.role };
    const { passwordHash: _, ...safeUser } = user;
    return { accessToken: await this.jwt.signAsync(payload), user: safeUser };
  }
}
