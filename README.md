# Jaffle Shop — dbt Core, Snowflake et Slim CI

Le projet final de la formation dbt, avec son intégration continue.

| Workflow | Quand | Ce qu'il fait |
|---|---|---|
| **CD** (`cd.yml`) | push sur `main` | `dbt build` en production, puis conserve `manifest.json` : **l'état** |
| **CI** (`ci.yml`) | Pull Request | récupère l'état, puis `dbt build --select state:modified+ --defer` |

La CI ne construit que les modèles modifiés et leurs descendants, dans un schéma propre à la
Pull Request (`DBT_GITHUB_CI_PR_<n>`). Les autres modèles sont lus dans `DBT_GITHUB_PROD`.
Sans état disponible, elle construit tout le projet.

## Secrets du dépôt

| Secret | Contenu |
|---|---|
| `DBT_SNOWFLAKE_ACCOUNT` | identifiant du compte, par exemple `orga-compte` |
| `DBT_USER` | utilisateur Snowflake |
| `DBT_PASSWORD` | son mot de passe |

Le rôle (`DBT_ROLE`), le warehouse, la base et les schémas ne sont pas secrets : ils sont dans
`profiles.yml` et dans les workflows.

## En local

```bash
uv sync
export DBT_SNOWFLAKE_ACCOUNT=… DBT_USER=… DBT_PASSWORD=… DBT_SCHEMA=DBT_STUDENT_PRENOM
uv run dbt deps
uv run dbt build
```
