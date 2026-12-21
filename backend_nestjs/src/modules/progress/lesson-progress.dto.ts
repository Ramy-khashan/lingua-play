import { ApiProperty, ApiPropertyOptional, PartialType } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { IsArray, IsBoolean, IsInt, IsOptional, IsUUID } from 'class-validator';

export class CreateLessonProgressDto {
  @ApiPropertyOptional({ format: 'uuid', description: 'Admins only. Defaults to the current user.' })
  @IsOptional()
  @IsUUID()
  studentId?: string;

  @ApiProperty({ format: 'uuid' })
  @IsUUID()
  lessonId: string;

  @ApiPropertyOptional()
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  watchedSec?: number;

  @ApiPropertyOptional()
  @IsOptional()
  @IsBoolean()
  completed?: boolean;

  @ApiPropertyOptional()
  @IsOptional()
  @IsArray()
  savedWords?: unknown[];
}

export class UpdateLessonProgressDto extends PartialType(CreateLessonProgressDto) {}
