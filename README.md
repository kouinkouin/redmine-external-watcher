# Redmine External Watcher

Plugin Redmine 7 : ajoute des adresses e-mail sans compte Redmine comme
observateurs externes d'une demande. Elles reçoivent un e-mail à chaque
nouvelle note, et rien d'autre.

## Installation

Le dossier doit s'appeler `redmine_external_watcher` (avec des `_`).

```bash
cd /chemin/vers/redmine
git clone https://github.com/kouinkouin/redmine-external-watcher.git plugins/redmine_external_watcher
bundle exec rake redmine:plugins:migrate RAILS_ENV=production
```

Redémarrer Redmine, puis donner les permissions dans *Administration > Rôles
et permissions*, section *Suivi des demandes* :

- **Voir les observateurs externes** : voir la liste des adresses ;
- **Gérer les observateurs externes** : voir, ajouter et retirer des adresses.

La liste apparaît dans la barre latérale de la demande, au-dessus des
observateurs habituels.

## Comportement

- Seul le texte de la note est envoyé. Si la mise à jour change aussi le
  statut, l'assigné, etc., ces changements ne figurent pas dans l'e-mail.
- Une mise à jour sans note n'envoie rien. La création de la demande et la
  modification d'une note existante non plus.
- Les notes privées ne sont jamais envoyées.
- Les notes d'une demande privée, ou d'un projet privé, sont envoyées :
  ajouter une adresse vaut autorisation.
- L'envoi ne dépend pas des événements cochés dans *Configuration >
  Notifications par e-mail*.
- Chaque adresse reçoit son propre e-mail et ne voit pas les autres.
- Le lien vers la demande n'est inclus que si elle est visible sans compte.
- Les fichiers et images joints ne sont pas inclus dans l'e-mail.
- L'en-tête et le pied de page des e-mails de Redmine sont ajoutés.

## Désinstallation

```bash
bundle exec rake redmine:plugins:migrate NAME=redmine_external_watcher VERSION=0 RAILS_ENV=production
```

Puis supprimer `plugins/redmine_external_watcher`.

## Tests

```bash
RAILS_ENV=test bundle exec rake redmine:plugins:test NAME=redmine_external_watcher
```
