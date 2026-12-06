package com.infoline.helpdesk.ticket;

/** Cycle de vie d'un ticket : OPEN (ouvert) -> IN_PROGRESS (en cours) -> RESOLVED (résolu). */
public enum TicketStatus {
  OPEN,
  IN_PROGRESS,
  RESOLVED
}
