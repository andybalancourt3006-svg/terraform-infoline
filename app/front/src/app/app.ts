import { Component, OnInit, computed, inject, signal } from '@angular/core';
import { DatePipe } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { AppVersion, Ticket, TicketService, TicketStatus } from './ticket.service';

@Component({
  selector: 'app-root',
  imports: [FormsModule, DatePipe],
  templateUrl: './app.html',
  styleUrl: './app.css',
})
export class App implements OnInit {
  private readonly api = inject(TicketService);

  /** Version du frontend, modifiée à chaque livraison pour la démonstration. */
  protected readonly frontVersion = '1.1.0';

  protected readonly tickets = signal<Ticket[]>([]);
  protected readonly backend = signal<AppVersion | null>(null);
  protected readonly error = signal<string | null>(null);

  /** v1.1 : nombre de tickets par statut, recalculé automatiquement quand la liste change. */
  protected readonly counts = computed(() => {
    const c: Record<TicketStatus, number> = { OPEN: 0, IN_PROGRESS: 0, RESOLVED: 0 };
    for (const t of this.tickets()) c[t.status]++;
    return c;
  });

  protected title = '';
  protected description = '';

  protected readonly statusLabels: Record<TicketStatus, string> = {
    OPEN: 'Ouvert',
    IN_PROGRESS: 'En cours',
    RESOLVED: 'Résolu',
  };
  protected readonly statuses: TicketStatus[] = ['OPEN', 'IN_PROGRESS', 'RESOLVED'];

  ngOnInit(): void {
    this.api.version().subscribe({ next: (v) => this.backend.set(v), error: () => this.backend.set(null) });
    this.refresh();
  }

  refresh(): void {
    this.api.list().subscribe({
      next: (list) => {
        this.tickets.set(list);
        this.error.set(null);
      },
      error: () => this.error.set("L'API ne répond pas."),
    });
  }

  create(): void {
    if (!this.title.trim()) {
      this.error.set('Le titre est obligatoire.');
      return;
    }
    this.api.create(this.title, this.description).subscribe({
      next: () => {
        this.title = '';
        this.description = '';
        this.refresh();
      },
      error: () => this.error.set('Création impossible.'),
    });
  }

  changeStatus(ticket: Ticket, status: TicketStatus): void {
    this.api.changeStatus(ticket.id, status).subscribe({
      next: () => this.refresh(),
      error: () => this.error.set('Changement de statut impossible.'),
    });
  }
}
