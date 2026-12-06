import { Injectable, inject } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';

export type TicketStatus = 'OPEN' | 'IN_PROGRESS' | 'RESOLVED';

export interface Ticket {
  id: number;
  title: string;
  description: string | null;
  status: TicketStatus;
  createdAt: string;
}

export interface AppVersion {
  version: string;
  environment: string;
}

/**
 * Toutes les URL commencent par /api : le navigateur parle au même serveur que la page,
 * et Nginx (dans le conteneur front) relaie ces appels vers le Service Kubernetes "api".
 */
@Injectable({ providedIn: 'root' })
export class TicketService {
  private readonly http = inject(HttpClient);

  list(): Observable<Ticket[]> {
    return this.http.get<Ticket[]>('/api/tickets');
  }

  create(title: string, description: string): Observable<Ticket> {
    return this.http.post<Ticket>('/api/tickets', { title, description });
  }

  changeStatus(id: number, status: TicketStatus): Observable<Ticket> {
    return this.http.patch<Ticket>(`/api/tickets/${id}/status`, { status });
  }

  version(): Observable<AppVersion> {
    return this.http.get<AppVersion>('/api/version');
  }
}
