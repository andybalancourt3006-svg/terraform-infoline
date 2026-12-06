package com.infoline.helpdesk.ticket;

import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

/** Spring Data génère automatiquement les requêtes SQL (SELECT, INSERT, UPDATE). */
public interface TicketRepository extends JpaRepository<Ticket, Long> {
  List<Ticket> findAllByOrderByCreatedAtDesc();
}
