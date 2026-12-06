package com.infoline.helpdesk;

import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.testcontainers.service.connection.ServiceConnection;
import org.springframework.context.annotation.Bean;
import org.testcontainers.postgresql.PostgreSQLContainer;

/**
 * Pendant les tests, Testcontainers démarre un VRAI PostgreSQL 17 dans un conteneur jetable
 * (même version qu'en production), puis le supprime à la fin.
 * @ServiceConnection branche automatiquement l'application sur ce conteneur.
 */
@TestConfiguration(proxyBeanMethods = false)
public class TestcontainersConfig {

  @Bean
  @ServiceConnection
  PostgreSQLContainer postgres() {
    return new PostgreSQLContainer("postgres:17-alpine");
  }
}
