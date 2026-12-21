import { ApiProperty, ApiPropertyOptional, PartialType } from '@nestjs/swagger';
import { IsOptional, IsString, IsUUID } from 'class-validator';

export class CreateVocabularyItemDto {
  @ApiPropertyOptional({ format: 'uuid' })
  @IsOptional()
  @IsUUID()
  lessonId?: string;

  @ApiProperty({ example: "commute" })
  @IsString()
  word: string;

  @ApiProperty({ example: "التنقّل اليومي للشغل" })
  @IsString()
  meaningAr: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  example?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  audioUrl?: string;
}

export class UpdateVocabularyItemDto extends PartialType(CreateVocabularyItemDto) {}
