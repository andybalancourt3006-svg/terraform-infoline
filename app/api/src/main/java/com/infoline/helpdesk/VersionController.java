package com.infoline.helpdesk;

import java.util.Map;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * Indique quelle version tourne et dans quel environnement.
 * Les deux valeurs viennent de variables d'environnement fournies par Kubernetes
 * (APP_VERSION = tag de l'image, APP_ENVIRONMENT = test / staging / prod).
 */
@RestController
public class VersionController {

  private final String version;
  private final String environment;

  public VersionController(
      @Value("${app.version}") String version,
      @Value("${app.environment}") String environment) {
    this.version = version;
    this.environment = environment;
  }

  @GetMapping("/api/version")
  public Map<String, String> version() {
    return Map.of("version", version, "environment", environment);
  }
}
