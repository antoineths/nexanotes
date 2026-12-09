# RAPPORT DevSecOps · NexaNotes
REMETTRE LE RULESET

**Nom(s)** : THOMAS Antoine

**Dépôt GitHub** : https://github.com/antoineths/nexanotes

## Jour 1 · Pipeline CI, SAST et secrets
**Lien de la première exécution verte** : https://github.com/antoineths/nexanotes/actions/runs/47848626412<br>
**Temps d'exécution du job** : 38 secondes<br>
**Capture de la protection de branche** : 
Ici on va pouvoir retrouvé 3 captures d'écran. Elles permettent de détaillé la mise en place la Ruleset.

<p align="center">
  <img src="Image/Protection_de_la_branche_1.png" width="800"><br><br>
  <img src="Image/Protection_de_la_branche_2.png" width="800"><br><br>
  <img src="Image/Protection_de_la_branche_3.png" width="800">
</p>

<br>**Findings Semgrep (règle, fichier:ligne, décision, justification)** :<br>

| Règle | Fichier | Décision | Justification |
|--------|----------|----------|---------------|
| sqli-string-concat | app/routes.py | Corriger | Détecte les requêtes SQL construites par concaténation de chaînes pouvant conduire à une injection SQL. |
| unsafe-yaml-load | app/routes.py | Corriger | Détecte les utilisations dangereuses de `yaml.load()` et recommande `yaml.safe_load()`. |

<br>**Findings Gitleaks (règle, fichier, décision, justification)** : 

| Règle | Fichier | Ligne | Décision | Justification |
|--------|----------|--------|----------|---------------|
| generic-api-key | app/config.py | 8 | Corriger | Clé API codée en dur détectée dans le dépôt. La valeur est désormais lue depuis une variable d'environnement. |

Fingerprint détecté :

```text
794211c4a840f45bc64b4365d89f5430271c4278:app/config.py:generic-api-key:8
```
### Réponse aux question

#### Le dossier `rules/` contient deux règles maisons. Lisez-les : que cherche chacune ? 

**Règle sqli.yml**<br>
Cette règle détecte les requêtes SQL construites par concaténation ou interpolation de variables utilisateur. Cette pratique peut permettre une injection SQL.

**Règle yaml-load.yml**<br>
Cette règle détecte l'utilisation non sécurisée de `yaml.load()`. La correction consiste à utiliser `yaml.safe_load()`.

#### Pourquoi `fetch-depth: 0`? Pourquoi `--redact` ?

**fetch-depth: 0 ?**<br>
Cette option permet à Gitleaks d'analyser l'intégralité de l'historique Git.

**--redact ?**<br>
Cette option masque les secrets détectés dans les logs GitHub Actions afin d'éviter leur divulgation.

## Jour 2 · Dépendances, image et IaC
**Nombre de CVE HIGH/CRITICAL avant / après (trivy fs, trivy image) :**<br>
Avant :

| Trivy | CRITICAL | HIGH | MEDIUM | LOW |
|--------|----------|------|--------|-----|
|FS|0|5|0|0|
|IMAGE|2|126|0|0|
|Python|0|11|0|0|

Après :

| Trivy | CRITICAL | HIGH | MEDIUM | LOW |
|--------|----------|------|--------|-----|
|FS|0|0|0|0|
|IMAGE|0|0|0|0|
|Python|0|0|0|0|

<br>**Exceptions déclarées (.trivyignore) et justification :**

**.trivyignore**<br>
Certaines vulnérabilités détectées par Trivy concernaient des composants système inclus dans l'image Debian de base et non directement l'application NexaNotes.
<p align="center">
  <img src="Image/.trivyignore.png" width="300">
</p>

<br>**Contrôles Checkov en échec avant / après, suppressions justifiées :**

**Avant les corrections :** <br>
`checkov -d infra/ --compact` : 4 vulnérabilités <br>
`checkov -d k8s/ --framework kubernetes --compact` : 5 vulnérabilités

<p align="center">
  <img src="Image/.checkov.png" width="600">
</p>

**Après les corrections :**<br> 
`checkov -d infra/ --compact` : 0 vulnérabilités <br>
`checkov -d k8s/ --framework kubernetes --compact` : 0 vulnérabilités

<p align="center">
  <img src="Image/Fin_du_TP_4.png" width="700">
</p>

## Jour 3 · DAST, SBOM et pipeline complet
**Alertes ZAP avant / après** :

Avant la correction, le scan DAST avec OWASP ZAP ne pouvait pas être exécuté correctement en raison d'un problèmes de communication entre les conteneurs Docker (résolution DNS et accès à l'application NexaNotes).

Erreurs observées :<br>
```text
Connection refused
Temporary failure in name resolution
```

Correctifs appliqués :<br>
- correction de la configuration réseau des conteneurs Docker ;
- correction du workflow GitHub Actions ;
- validation du démarrage de NexaNotes avant le lancement du scan ;
- correction des permissions nécessaires au fonctionnement du conteneur.

Après correction :<br>
- le job `dast` s'exécute correctement ;
- OWASP ZAP peut accéder à l'application ;
- le pipeline complet est validé.

<p align="center">
  <img src="Image/Fin_du_TP_5.png" width="700">
</p>

<br>**SBOM : nombre de composants, dont transitifs ; composant le plus surprenant** :

Nombre total de composants : **2805**<br>
Nombre de bibliothèques Python identifiées : **16**<br><br>
Le nombre de composants est supérieur au nombre de dépendances déclarées dans `requirements.txt`. Cela s'explique par la présence : des dépendances transitives Python, des bibliothèques système Debian incluses dans l'image Docker et des exécutables et composants du système d'exploitation.<br>Le composant le plus surprenant est la présence d'un très grand nombre de bibliothèques système Debian (openssl, libc6, libc-bin, ncurses, perl, etc.) qui apparaissent dans le SBOM.

**Branche piège : quel job a arrêté chaque faille ?**

| Type de faille | Job ayant détecté la faille |
|---------------|----------------------------|
| Injection SQL | sast (Semgrep) |
| Utilisation de yaml.load() | sast (Semgrep) |
| Secret PAPERVAULT_API_KEY | secrets (Gitleaks) |
| Dépendances Python vulnérables | sca (Trivy filesystem) |
| Vulnérabilités de l'image Docker | image-scan (Trivy image) |
| Mauvaise configuration Kubernetes | image-scan / iac |
| Mauvaise configuration Terraform | iac (Checkov) |
| Faiblesses applicatives détectées dynamiquement | dast (ZAP) |
| Vulnérabilités identifiées via le SBOM | sbom (Grype) |