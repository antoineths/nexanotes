# Security Policy
## Objectif

NexaNotes applique des contrôles DevSecOps automatiques afin de détecter les vulnérabilités, les secrets exposés et les mauvaises pratiques de sécurité avant fusion dans la branche principale.

## Quality Gates bloquants

Les éléments suivants bloquent la fusion :

- Échec du workflow build-test
- Échec du workflow sast (Semgrep)
- Échec du workflow secrets (Gitleaks)
- Échec du workflow sca (Trivy)
- Échec du workflow image-scan (Trivy image)

## Délais de correction

| Gravité | Délai maximal |
|----------|----------|
| CRITICAL | 24 heures |
| HIGH | 7 jours |
| MEDIUM | 30 jours |
| LOW | Prochaine maintenance |

## Gestion des exceptions

Toute exception doit comporter :

- une justification métier
- le responsable du risque
- une référence de ticket
- une date d'expiration

Les exceptions sont limitées dans le temps et doivent être réévaluées avant expiration.

## Éléments interdits

- secrets codés en dur dans le code source
- utilisation de yaml.load() sur des données non fiables
- concaténation SQL
- dépendances contenant des vulnérabilités HIGH ou CRITICAL corrigées
- exécution de conteneurs avec l'utilisateur root

## Validation

Toute Pull Request doit obtenir l'ensemble des contrôles obligatoires avant fusion.