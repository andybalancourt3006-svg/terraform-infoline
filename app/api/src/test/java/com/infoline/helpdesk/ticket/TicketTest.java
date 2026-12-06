package com.infoline.helpdesk.ticket;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

/** Test unitaire : aucune base de données, aucun Spring, uniquement la logique de la classe Ticket. */
class TicketTest {

  @Test
  void newTicketIsOpen() {
    Ticket ticket = new Ticket("Écran noir", null);
    assertThat(ticket.getStatus()).isEqualTo(TicketStatus.OPEN);
  }

  @Test
  void changingStatusUpdatesTimestamp() throws InterruptedException {
    Ticket ticket = new Ticket("Écran noir", null);
    var before = ticket.getUpdatedAt();
    Thread.sleep(5);
    ticket.changeStatus(TicketStatus.RESOLVED);
    assertThat(ticket.getStatus()).isEqualTo(TicketStatus.RESOLVED);
    assertThat(ticket.getUpdatedAt()).isAfter(before);
  }
}
