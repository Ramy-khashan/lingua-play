import { HttpClient } from '@angular/common/http';
import { computed, inject, Injectable, signal } from '@angular/core';
import { Router } from '@angular/router';
import { Observable, tap } from 'rxjs';
import { environment } from '../../environments/environment';
import { AuthUser } from './models';

const TOKEN_KEY = 'admin.token';
const USER_KEY = 'admin.user';

function read(key: string): string | null {
  try {
    return localStorage.getItem(key);
  } catch {
    return null;
  }
}

@Injectable({ providedIn: 'root' })
export class AuthService {
  private readonly http = inject(HttpClient);
  private readonly router = inject(Router);

  readonly token = signal<string | null>(read(TOKEN_KEY));
  readonly user = signal<AuthUser | null>(JSON.parse(read(USER_KEY) ?? 'null'));
  readonly isLoggedIn = computed(() => !!this.token());

  login(email: string, password: string): Observable<{ accessToken: string; user: AuthUser }> {
    return this.http
      .post<{ accessToken: string; user: AuthUser }>(`${environment.apiUrl}/auth/login`, { email, password })
      .pipe(
        tap(({ accessToken, user }) => {
          this.token.set(accessToken);
          this.user.set(user);
          try {
            localStorage.setItem(TOKEN_KEY, accessToken);
            localStorage.setItem(USER_KEY, JSON.stringify(user));
          } catch {
            /* storage unavailable: keep the session in memory */
          }
        }),
      );
  }

  logout(): void {
    this.token.set(null);
    this.user.set(null);
    try {
      localStorage.removeItem(TOKEN_KEY);
      localStorage.removeItem(USER_KEY);
    } catch {
      /* ignore */
    }
    this.router.navigateByUrl('/login');
  }
}
