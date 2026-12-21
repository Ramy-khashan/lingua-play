import { Body, Controller, Delete, Get, Param, ParseUUIDPipe, Patch, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { Public } from '../../common/decorators/public.decorator.js';
import { Roles } from '../../common/decorators/roles.decorator.js';
import { PaginationDto } from '../../common/dto/pagination.dto.js';
import { Role } from '../../users/role.enum.js';
import { CreateVocabularyItemDto, UpdateVocabularyItemDto } from './vocabulary-item.dto.js';
import { VocabularyItemService } from './vocabulary-item.service.js';

@ApiTags('vocabulary')
@ApiBearerAuth()
@Controller('vocabulary')
export class VocabularyItemController {
  constructor(private readonly vocabularyItemService: VocabularyItemService) {}

  @Public()
  @Get()
  findAll(@Query() query: PaginationDto) {
    return this.vocabularyItemService.findAll(query);
  }

  @Public()
  @Get(':id')
  findOne(@Param('id', ParseUUIDPipe) id: string) {
    return this.vocabularyItemService.findOne(id);
  }

  @Roles(Role.ADMIN)
  @Post()
  create(@Body() dto: CreateVocabularyItemDto) {
    return this.vocabularyItemService.create(dto);
  }

  @Roles(Role.ADMIN)
  @Patch(':id')
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdateVocabularyItemDto) {
    return this.vocabularyItemService.update(id, dto);
  }

  @Roles(Role.ADMIN)
  @Delete(':id')
  remove(@Param('id', ParseUUIDPipe) id: string) {
    return this.vocabularyItemService.remove(id);
  }
}
