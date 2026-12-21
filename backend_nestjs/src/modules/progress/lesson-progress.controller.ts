import { Body, Controller, Delete, Get, Param, ParseUUIDPipe, Patch, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { JwtPayload } from '../../auth/jwt-payload.js';
import { CurrentUser } from '../../common/decorators/current-user.decorator.js';
import { Roles } from '../../common/decorators/roles.decorator.js';
import { PaginationDto } from '../../common/dto/pagination.dto.js';
import { Role } from '../../users/role.enum.js';
import { CreateLessonProgressDto, UpdateLessonProgressDto } from './lesson-progress.dto.js';
import { LessonProgressService } from './lesson-progress.service.js';

@ApiTags('progress')
@ApiBearerAuth()
@Controller('progress')
export class LessonProgressController {
  constructor(private readonly lessonProgressService: LessonProgressService) {}

  /** Admins see everything; everyone else only sees their own records. */
  private scope(user: JwtPayload) {
    return user.role === Role.ADMIN ? {} : { studentId: user.sub };
  }

  @Get()
  findAll(@Query() query: PaginationDto, @CurrentUser() user: JwtPayload) {
    return this.lessonProgressService.findAll(query, this.scope(user));
  }

  @Get(':id')
  findOne(@Param('id', ParseUUIDPipe) id: string, @CurrentUser() user: JwtPayload) {
    return this.lessonProgressService.findOne(id, this.scope(user));
  }

  @Post()
  create(@Body() dto: CreateLessonProgressDto, @CurrentUser() user: JwtPayload) {
    if (user.role !== Role.ADMIN || !dto.studentId) dto.studentId = user.sub;
    return this.lessonProgressService.create(dto);
  }

  @Roles(Role.ADMIN, Role.STUDENT)
  @Patch(':id')
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdateLessonProgressDto, @CurrentUser() user: JwtPayload) {
    return this.lessonProgressService.update(id, dto, this.scope(user));
  }

  @Roles(Role.ADMIN, Role.STUDENT)
  @Delete(':id')
  remove(@Param('id', ParseUUIDPipe) id: string, @CurrentUser() user: JwtPayload) {
    return this.lessonProgressService.remove(id, this.scope(user));
  }
}
