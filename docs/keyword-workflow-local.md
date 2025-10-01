# Workflow n8n - Keyword vers Citation (Etapes 1 a 5)

## Apercu
- Webhook `POST /quotes/ingest` recoit un mot-cle (`keyword`).
- Appel `quotable.io` pour extraire jusqu'a 5 citations.
- Message Telegram avec inline keyboard + enumerations.
- Webhook `POST /quotes/selection` recoit le `callback_query` Telegram.
- Requete sur `quotable.io` pour retrouver la citation choisie et renvoyer un payload pret pour les etapes 6 a 11.

## Variables d'environnement
Configurer ces variables avant de lancer n8n (copier `.env.example` vers `.env`):
- `TELEGRAM_BOT_TOKEN`: token du bot Telegram.
- `TELEGRAM_CHAT_ID`: chat cible pour l'envoi des citations (utilisateur ou groupe autorise).
- `PUBLIC_WEBHOOK_BASE_URL`: URL publique (ngrok, n8n tunnel...) qui pointe vers votre instance n8n.

## Import dans n8n
1. Demarrer n8n en local (`npx n8n start` ou docker) avec le repertoire courant monte dans `/home/node/.n8n`.
2. Dans l'UI n8n, cliquer sur *Import from File* et choisir `n8n/workflows/keyword-quote-selection.json`.
3. Verifier que le workflow *Keyword Quote Selection* apparait (laissez-le inactif pour les tests manuels).

## Test local - Etapes 1 a 3
1. Lancer un tunnel HTTP vers votre n8n (ex: `n8n tunnel --port 5678` ou `ngrok http 5678`).
2. Recuperer les URLs webhook sur chaque node `Webhook` (onglet *Webhook URLs*).
   - `quotes/ingest` sera utilise pour l'appel initial.
3. Appeler le webhook initial :
   ```bash
   curl -X POST "$PUBLIC_WEBHOOK_BASE_URL/webhook/quotes/ingest"      -H "Content-Type: application/json"      -d '{"keyword": "discipline"}'
   ```
4. Verifier sur Telegram que le bot envoie la liste des citations avec les boutons inline.

## Configuration du webhook Telegram (Etape 4)
1. Copier l'URL `Production` du node `Selection Webhook` (`/webhook/quotes/selection`).
2. Definir le webhook Telegram :
   ```bash
   curl "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/setWebhook?url=$PUBLIC_WEBHOOK_BASE_URL/webhook/quotes/selection"
   ```
3. Telegram redirigera les `callback_query` vers n8n; cliquer sur un bouton inline doit declencher un nouveau run.

## Etape 5 - Verification
1. Dans l'execution declenchee par la selection Telegram, verifiez le node `Prepare Step 6 Payload`.
2. Le payload resultant contient :
   ```json
   {
     "quoteId": "<id-quotable>",
     "quote": "<texte>",
     "author": "<auteur>",
     "keyword": "<mot-cle initial>"
   }
   ```
3. Ce noeud constitue le point d'entree pour la suite du workflow (recherche photo auteur, VO3, branding, etc.).

## Notes
- L'API `https://api.quotable.io` est publique et ne requiert pas de cle.
- Le message Telegram est envoye en texte brut (pas de Markdown) pour simplifier l'echappement.
- Les reponses HTTP du workflow sont :
  - 202 si le message est envoye.
  - 404 si aucune citation n'a ete trouvee.
  - 400 si le payload est invalide.
- Pour reinitialiser le webhook Telegram :
  ```bash
  curl "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/deleteWebhook"
  ```

## Lancement via Docker
1. Construire l'image locale :
   ```bash
   docker build -t n8n-quotes-local .
   ```
2. Lancer n8n en liant le fichier d'environnement :
   ```bash
   docker run --rm -it --env-file .env -p 5678:5678 -v ${PWD}/.n8n:/home/node/.n8n n8n-quotes-local
   ```
   (Cree le dossier `.n8n` a la racine si necessaire pour persister les donnees et les executions.)
3. Ouvre http://localhost:5678 pour acceder a l'UI n8n. Le workflow `Keyword Quote Selection` est importe automatiquement au demarrage.
