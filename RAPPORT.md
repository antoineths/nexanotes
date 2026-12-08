# RAPPORT DevSecOps · NexaNotes

<<<<<<< HEAD
Nom(s) : THOMAS Antoine
=======
Nom(s) :THOMAS Antoine
>>>>>>> d6c88a4 (docs: update report1)
Dépôt GitHub : https://github.com/antoineths/nexanotes

## Jour 1 · Pipeline CI, SAST et secrets
- Lien de la première exécution verte : https://github.com/antoineths/nexanotes/actions/runs/47848626412
<<<<<<< HEAD
- Temps d'exécution du job : 38 sec 
- Capture de la protection de branche : Image (Protection de la branche 1, Protection de la branche 2 et Protection de la branche 3)
- Findings Semgrep (règle, fichier:ligne, décision, justification) : | sqli-string-concat | Corriger | Détecte les requêtes SQL construites par concaténation de chaînes pouvant conduire à une injection SQL. |
                                                                     | unsafe-yaml-load | Corriger | Détecte les utilisations dangereuses de yaml.load() et recommande yaml.safe_load(). |
- Findings Gitleaks (règle, fichier, décision, justification) : | generic-api-key | app/config.py | 8 | Corriger | 794211c4a840f45bc64b4365d89f5430271c4278:app/config.py:generic-api-key:8
- Règle : generic-api-key
- Fichier : app/config.py
- Ligne : 8
- Décision : Corriger
- Justification : Clé API codée en dur détectée dans le dépôt. La valeur est désormais lue depuis une variable d'environnement.
=======
- Temps d'exécution du job : 38 sec 
- Capture de la protection de branche : Image (Protection de la branche 1, Protection de la branche 2 et Protection de la branche 3)
- Findings Semgrep (règle, fichier:ligne, décision, justification) : | sqli-string-concat | Corriger | Détecte les requêtes SQL construites par concaténation de chaînes pouvant conduire à une injection SQL. |
                                                                     | unsafe-yaml-load | Corriger | Détecte les utilisations dangereuses de yaml.load() et recommande yaml.safe_load(). |
- Findings Gitleaks (règle, fichier, décision, justification) : | generic-api-key | app/config.py | 8 | Corriger | 794211c4a840f45bc64b4365d89f5430271c4278:app/config.py:generic-api-key:8
- Règle : generic-api-key
- Fichier : app/config.py
- Ligne : 8
- Décision : Corriger
- Justification : Clé API codée en dur détectée dans le dépôt. La valeur est désormais lue depuis une variable d'environnement.
>>>>>>> d6c88a4 (docs: update report1)

| Règle | Fichier | Ligne | Décision | Justification |
|--------|----------|--------|----------|---------------|
| generic-api-key | app/config.py | 8 | Corriger | Clé API codée en dur détectée dans le dépôt. La valeur est désormais lue depuis une variable d'environnement. |

Fingerprint détecté :

```text
794211c4a840f45bc64b4365d89f5430271c4278:app/config.py:generic-api-key:8
```

## Jour 2 · Dépendances, image et IaC
- Nombre de CVE HIGH/CRITICAL avant / après (trivy fs, trivy image) :Trivy fs : 5 HIGH/0 CRITICAL. Trivy image : Python 11 HIGH/0 CRITICAL; Debian 126 HIGH/ 2 CRITICAL
- Exceptions déclarées (.trivyignore) et justification :
- Contrôles Checkov en échec avant / après, suppressions justifiées :

## Jour 3 · DAST, SBOM et pipeline complet
- Alertes ZAP avant / après :
- SBOM : nombre de composants, dont transitifs ; composant le plus surprenant :
- Branche piège : quel job a arrêté chaque faille ?
- Mini-audit : non-conformités trouvées et corrections proposées :
