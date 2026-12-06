import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { App } from './app';

/**
 * Tests du composant principal. HttpTestingController remplace la vraie API :
 * on vérifie quelles requêtes le front envoie et comment il affiche les réponses.
 */
describe('App', () => {
  let http: HttpTestingController;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [App],
      providers: [provideHttpClient(), provideHttpClientTesting()],
    }).compileComponents();
    http = TestBed.inject(HttpTestingController);
  });

  afterEach(() => http.verify());

  function start() {
    const fixture = TestBed.createComponent(App);
    fixture.detectChanges(); // déclenche ngOnInit
    return fixture;
  }

  it('affiche le titre de l application', () => {
    const fixture = start();
    http.expectOne('/api/version').flush({ version: 'sha-abc1234', environment: 'test' });
    http.expectOne('/api/tickets').flush([]);
    fixture.detectChanges();
    const page = fixture.nativeElement as HTMLElement;
    expect(page.querySelector('h1')?.textContent).toContain('InfoLine Helpdesk');
  });

  it('affiche la version et l environnement renvoyés par l API', () => {
    const fixture = start();
    http.expectOne('/api/version').flush({ version: 'sha-abc1234', environment: 'staging' });
    http.expectOne('/api/tickets').flush([]);
    fixture.detectChanges();
    const version = (fixture.nativeElement as HTMLElement).querySelector('[data-testid="version"]');
    expect(version?.textContent).toContain('sha-abc1234');
    expect(version?.textContent).toContain('staging');
  });

  it('affiche la liste des tickets', () => {
    const fixture = start();
    http.expectOne('/api/version').flush({ version: 'dev', environment: 'local' });
    http.expectOne('/api/tickets').flush([
      { id: 1, title: 'Imprimante HS', description: 'Bureau 12', status: 'OPEN', createdAt: '2026-12-06T10:00:00Z' },
      { id: 2, title: 'VPN lent', description: null, status: 'RESOLVED', createdAt: '2026-12-06T11:00:00Z' },
    ]);
    fixture.detectChanges();
    const rows = (fixture.nativeElement as HTMLElement).querySelectorAll('tbody tr');
    expect(rows.length).toBe(2);
    expect(rows[0].textContent).toContain('Imprimante HS');
  });

  it('v1.1 : affiche le nombre de tickets par statut', () => {
    const fixture = start();
    http.expectOne('/api/version').flush({ version: 'dev', environment: 'local' });
    http.expectOne('/api/tickets').flush([
      { id: 1, title: 'A', description: null, status: 'OPEN', createdAt: '2026-12-06T10:00:00Z' },
      { id: 2, title: 'B', description: null, status: 'OPEN', createdAt: '2026-12-06T10:00:00Z' },
      { id: 3, title: 'C', description: null, status: 'RESOLVED', createdAt: '2026-12-06T10:00:00Z' },
    ]);
    fixture.detectChanges();
    const summary = (fixture.nativeElement as HTMLElement).querySelector('[data-testid="summary"]')?.textContent ?? '';
    expect(summary).toContain('Ouvert : 2');
    expect(summary).toContain('En cours : 0');
    expect(summary).toContain('Résolu : 1');
  });

  it('refuse de créer un ticket sans titre (aucune requête envoyée)', () => {
    const fixture = start();
    http.expectOne('/api/version').flush({ version: 'dev', environment: 'local' });
    http.expectOne('/api/tickets').flush([]);
    fixture.componentInstance.create();
    http.expectNone({ method: 'POST', url: '/api/tickets' });
    fixture.detectChanges();
    expect((fixture.nativeElement as HTMLElement).querySelector('.error')?.textContent).toContain('obligatoire');
  });

  it('envoie un POST puis recharge la liste lors de la création', () => {
    const fixture = start();
    http.expectOne('/api/version').flush({ version: 'dev', environment: 'local' });
    http.expectOne('/api/tickets').flush([]);
    const app = fixture.componentInstance as unknown as { title: string; description: string; create(): void };
    app.title = 'Écran noir';
    app.description = 'Poste 7';
    app.create();
    const post = http.expectOne({ method: 'POST', url: '/api/tickets' });
    expect(post.request.body).toEqual({ title: 'Écran noir', description: 'Poste 7' });
    post.flush({ id: 3, title: 'Écran noir', description: 'Poste 7', status: 'OPEN', createdAt: '2026-12-06T12:00:00Z' });
    http.expectOne('/api/tickets').flush([]);
  });
});
