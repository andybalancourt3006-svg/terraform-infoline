#!/bin/sh
# ============================================================
# Création des comptes PostgreSQL d'InfoLine (principe du moindre privilège)
# Exécuté UNE SEULE FOIS par l'image postgres, au premier démarrage (base vide).
#   - postgres        : super-administrateur, réservé à l'administrateur système
#   - infoline_owner  : propriétaire du schéma, utilisé UNIQUEMENT par Flyway (migrations)
#   - infoline_app    : compte de l'application : lire / écrire des tickets, rien d'autre
# Les mots de passe viennent de variables d'environnement (Secret Kubernetes / fichier .env).
# ============================================================
set -eu

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<SQL
CREATE ROLE infoline_owner LOGIN PASSWORD '${DB_OWNER_PASSWORD}';
CREATE ROLE infoline_app   LOGIN PASSWORD '${DB_APP_PASSWORD}';

-- Personne d'autre ne peut se connecter à la base ni créer d'objets dans le schéma public
REVOKE ALL ON DATABASE ${POSTGRES_DB} FROM PUBLIC;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
GRANT CONNECT ON DATABASE ${POSTGRES_DB} TO infoline_owner, infoline_app;

-- Le propriétaire peut créer les tables (migrations Flyway)
ALTER SCHEMA public OWNER TO infoline_owner;

-- L'application peut seulement lire et écrire dans les tables créées par le propriétaire
GRANT USAGE ON SCHEMA public TO infoline_app;
ALTER DEFAULT PRIVILEGES FOR ROLE infoline_owner IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO infoline_app;
ALTER DEFAULT PRIVILEGES FOR ROLE infoline_owner IN SCHEMA public
  GRANT USAGE, SELECT ON SEQUENCES TO infoline_app;
SQL
echo "Comptes infoline_owner et infoline_app créés."
