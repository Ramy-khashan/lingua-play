import { HttpClient, HttpParams } from '@angular/common/http';
import { inject, Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { environment } from '../../environments/environment';
import { Paginated } from './models';

type Row = Record<string, unknown> & { id: string };

@Injectable({ providedIn: 'root' })
export class ApiService {
  private readonly http = inject(HttpClient);
  private readonly base = environment.apiUrl;

  list(route: string, page = 1, limit = 20, search = ''): Observable<Paginated<Row>> {
    let params = new HttpParams().set('page', page).set('limit', limit);
    if (search) params = params.set('search', search);
    return this.http.get<Paginated<Row>>(`${this.base}/${route}`, { params });
  }

  get(route: string, id: string): Observable<Row> {
    return this.http.get<Row>(`${this.base}/${route}/${id}`);
  }

  create(route: string, body: unknown): Observable<Row> {
    return this.http.post<Row>(`${this.base}/${route}`, body);
  }

  update(route: string, id: string, body: unknown): Observable<Row> {
    return this.http.patch<Row>(`${this.base}/${route}/${id}`, body);
  }

  remove(route: string, id: string): Observable<void> {
    return this.http.delete<void>(`${this.base}/${route}/${id}`);
  }
}
