package com.infoline.helpdesk;

import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.infoline.helpdesk.ticket.TicketRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

/**
 * Tests d'intégration : on démarre toute l'application + un vrai PostgreSQL,
 * puis on appelle l'API comme le ferait le navigateur.
 */
@SpringBootTest
@AutoConfigureMockMvc
@Import(TestcontainersConfig.class)
class TicketApiIntegrationTest {

  @Autowired MockMvc mvc;
  @Autowired TicketRepository repository;

  @BeforeEach
  void cleanDatabase() {
    repository.deleteAll();
  }

  @Test
  void createdTicketIsStoredAndListed() throws Exception {
    mvc.perform(post("/api/tickets")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"title\":\"Imprimante HS\",\"description\":\"Bureau 12\"}"))
        .andExpect(status().isCreated())
        .andExpect(jsonPath("$.id").isNumber())
        .andExpect(jsonPath("$.status").value("OPEN"));

    mvc.perform(get("/api/tickets"))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$", hasSize(1)))
        .andExpect(jsonPath("$[0].title").value("Imprimante HS"));
  }

  @Test
  void ticketWithoutTitleIsRejected() throws Exception {
    mvc.perform(post("/api/tickets")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"title\":\"   \"}"))
        .andExpect(status().isBadRequest());
  }

  @Test
  void statusCanBeChanged() throws Exception {
    String body = mvc.perform(post("/api/tickets")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"title\":\"VPN inaccessible\"}"))
        .andReturn().getResponse().getContentAsString();
    long id = Long.parseLong(body.replaceAll(".*\"id\":(\\d+).*", "$1"));

    mvc.perform(patch("/api/tickets/" + id + "/status")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"status\":\"IN_PROGRESS\"}"))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.status").value("IN_PROGRESS"));
  }

  @Test
  void unknownTicketReturns404() throws Exception {
    mvc.perform(patch("/api/tickets/999999/status")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"status\":\"RESOLVED\"}"))
        .andExpect(status().isNotFound());
  }

  @Test
  void versionEndpointAnswers() throws Exception {
    mvc.perform(get("/api/version"))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.version").exists())
        .andExpect(jsonPath("$.environment").exists());
  }

  @Test
  void healthProbesAreUp() throws Exception {
    mvc.perform(get("/actuator/health/readiness")).andExpect(status().isOk());
    mvc.perform(get("/actuator/health/liveness")).andExpect(status().isOk());
  }
}
