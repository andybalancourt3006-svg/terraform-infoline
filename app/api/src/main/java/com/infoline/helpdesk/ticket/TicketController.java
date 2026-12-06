package com.infoline.helpdesk.ticket;

import com.infoline.helpdesk.ticket.TicketRequests.CreateTicket;
import com.infoline.helpdesk.ticket.TicketRequests.UpdateStatus;
import jakarta.validation.Valid;
import java.util.List;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

/**
 * API REST des tickets.
 *   GET   /api/tickets              -> liste
 *   POST  /api/tickets              -> création
 *   PATCH /api/tickets/{id}/status  -> changement de statut
 * Chaque action écrit un log "événement applicatif" qui sera retrouvé dans Kibana.
 */
@RestController
@RequestMapping("/api/tickets")
public class TicketController {

  private static final Logger log = LoggerFactory.getLogger(TicketController.class);

  private final TicketRepository repository;

  public TicketController(TicketRepository repository) {
    this.repository = repository;
  }

  @GetMapping
  public List<Ticket> list() {
    return repository.findAllByOrderByCreatedAtDesc();
  }

  @PostMapping
  @ResponseStatus(HttpStatus.CREATED)
  public Ticket create(@Valid @RequestBody CreateTicket request) {
    Ticket saved = repository.save(new Ticket(request.title().trim(), request.description()));
    log.info("TICKET_CREATED id={} title=\"{}\"", saved.getId(), saved.getTitle());
    return saved;
  }

  @PatchMapping("/{id}/status")
  public Ticket updateStatus(@PathVariable Long id, @Valid @RequestBody UpdateStatus request) {
    Ticket ticket = repository.findById(id).orElseThrow(() -> {
      log.warn("TICKET_NOT_FOUND id={}", id);
      return new ResponseStatusException(HttpStatus.NOT_FOUND, "Ticket " + id + " introuvable");
    });
    TicketStatus previous = ticket.getStatus();
    ticket.changeStatus(request.status());
    Ticket saved = repository.save(ticket);
    log.info("TICKET_STATUS_CHANGED id={} from={} to={}", id, previous, saved.getStatus());
    return saved;
  }
}
