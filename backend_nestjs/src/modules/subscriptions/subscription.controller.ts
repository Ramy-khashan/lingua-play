import { Body, Controller, Delete, Get, Param, ParseUUIDPipe, Patch, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { JwtPayload } from '../../auth/jwt-payload.js';
import { CurrentUser } from '../../common/decorators/current-user.decorator.js';
import { Roles } from '../../common/decorators/roles.decorator.js';
import { PaginationDto } from '../../common/dto/pagination.dto.js';
import { Role } from '../../users/role.enum.js';
import { CreateSubscriptionDto, UpdateSubscriptionDto } from './subscription.dto.js';
import { SubscriptionService } from './subscription.service.js';

@ApiTags('subscriptions')
@ApiBearerAuth()
@Controller('subscriptions')
export class SubscriptionController {
  constructor(private readonly subscriptionService: SubscriptionService) {}

  /** Admins see everything; everyone else only sees their own records. */
  private scope(user: JwtPayload) {
    return user.role === Role.ADMIN ? {} : { studentId: user.sub };
  }

  @Get()
  findAll(@Query() query: PaginationDto, @CurrentUser() user: JwtPayload) {
    return this.subscriptionService.findAll(query, this.scope(user));
  }

  @Get(':id')
  findOne(@Param('id', ParseUUIDPipe) id: string, @CurrentUser() user: JwtPayload) {
    return this.subscriptionService.findOne(id, this.scope(user));
  }

  @Roles(Role.ADMIN)
  @Post()
  create(@Body() dto: CreateSubscriptionDto, @CurrentUser() user: JwtPayload) {
    if (user.role !== Role.ADMIN || !dto.studentId) dto.studentId = user.sub;
    return this.subscriptionService.create(dto);
  }

  @Roles(Role.ADMIN)
  @Patch(':id')
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdateSubscriptionDto, @CurrentUser() user: JwtPayload) {
    return this.subscriptionService.update(id, dto, this.scope(user));
  }

  @Roles(Role.ADMIN)
  @Delete(':id')
  remove(@Param('id', ParseUUIDPipe) id: string, @CurrentUser() user: JwtPayload) {
    return this.subscriptionService.remove(id, this.scope(user));
  }
}
