package com.infoline.helpdesk.ticket;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/** Formats JSON acceptés par l'API. Les contraintes renvoient une erreur 400 si elles ne sont pas respectées. */
public final class TicketRequests {

  private TicketRequests() {}

  public record CreateTicket(
      @NotBlank(message = "Le titre est obligatoire") @Size(max = 120) String title,
      @Size(max = 2000) String description) {}

  public record UpdateStatus(@NotNull(message = "Le statut est obligatoire") TicketStatus status) {}
}
