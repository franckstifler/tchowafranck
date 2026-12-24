-----
title: Au delà du buzz, regard critique sur l'expérience utilisateur dans la digitalisation des services publics au Cameroun
slug: au-dela-du-buzz-regard-critique-sur-l-experience-utilisateur-dans-la-digitalisation-des-services-publics-au-cameroun
published: true
published_date: 2026-03-09 12:00:00
blurb: La digitalisation promet efficacité et accessibilité. Mais quand les portails publics échouent sur les bases de l'expérience utilisateur, ils deviennent une nouvelle barrière.
language: fr
translation_key: web-apps-quality-cameroon
tags: cameroon, ux, ui, govtech, digitalisation, public-service, security
-----

Bonjour à tous,

Cela fait des mois que je voulais écrire cet article. Au Cameroun, on entend le mot "digitalisation" partout. On nous la présente comme la solution aux files d'attente, à la corruption, aux déplacements vers Yaoundé pour de simples documents, et aux bureaux qui n'ouvrent que certains jours.

Mais il y a une question qu'on pose rarement: que se passe-t-il quand les outils digitaux eux-mêmes sont cassés?

J'ai testé deux sites publics censés aider les citoyens: le portail AIGLES pour les agents publics et le site RH du Ministère des Enseignements Secondaires. Ce que j'ai trouvé est décevant, et explique pourquoi beaucoup de Camerounais préfèrent encore se déplacer physiquement.

## Ce que la digitalisation devrait signifier

Avant de parler des problèmes, il faut définir ce qu'un bon service digital devrait offrir.

D'abord, un site qui fonctionne vraiment. Il doit être accessible, charger correctement, et donner des informations pratiques: les documents nécessaires, les horaires, les étapes à suivre. Si je dois me déplacer pour découvrir qu'un service n'est disponible que le jeudi, le site a échoué.

Ensuite, un moyen de suivre son dossier. Personne n'aime aller dans un bureau juste pour demander si son dossier est déjà traité. Un bon service digital devrait afficher un statut clair: reçu, en cours, approuvé, rejeté. Cela économise du temps, de l'argent, et réduit les opportunités de corruption.

Enfin, un design centré sur l'utilisateur. Le service n'est pas fait pour l'administration, mais pour le citoyen. Si les gens ne comprennent pas comment se connecter, s'ils ont besoin d'un ami pour lire les instructions, ou si le site ne marche que sur ordinateur avec une connexion rapide, il ne remplit pas sa mission.

## Le cas du portail AIGLES

Le portail AIGLES est censé permettre aux agents publics de gérer leur carrière, consulter leurs bulletins de paie, suivre des promotions, et mettre à jour certaines informations.

Il y a des points positifs. Le site existe, il est de nouveau accessible, et les bulletins peuvent être téléchargés une fois connecté.

Mais les problèmes restent nombreux.

Trouver le bon site n'est pas toujours évident. Pendant longtemps, le site était indisponible, et les recherches Google renvoyaient vers d'anciens liens ou d'autres services.

La connexion est confuse. Le champ demande un identifiant ou login, mais sans expliquer ce qu'il faut entrer: email, matricule, nom d'utilisateur? Il n'y a pas de solution claire pour réinitialiser son mot de passe. Quand on clique sur le bouton de connexion, il peut ne rien se passer pendant quelques secondes, sans indication.

Le problème des anciens et nouveaux matricules ajoute encore de la confusion. Beaucoup d'agents ont deux références. Un simple outil permettant de retrouver le nouveau matricule à partir de l'ancien aiderait énormément, mais il n'existe pas.

La navigation est également étrange. Après connexion, on arrive sur une page dont le chemin n'est pas clair. Recharger la page peut déconnecter l'utilisateur. Les menus ne sont pas toujours placés là où les gens les attendent. Les notifications montrent souvent les mêmes messages peu utiles.

Les traductions posent aussi problème. Changer de langue peut bloquer la page, et certaines traductions sont absentes.

Enfin, le support renvoie parfois vers le monde physique. Dire à un enseignant de Maroua d'aller à la Maison des usagers à Yaoundé n'est pas une solution digitale.

## Le cas du site RH du MINESEC

Si AIGLES a surtout des problèmes de design, le site RH du MINESEC a un problème encore plus basique: il est souvent inaccessible.

Un site public qui ne fonctionne pas avec certains opérateurs réseau pose un vrai problème. C'est comme un service qui n'accepte que les citoyens venant d'une route précise.

Quand le site est accessible, il est lourd. Beaucoup de fichiers CSS, beaucoup de JavaScript, des images lourdes, parfois sans lien direct avec l'objectif de la page. Sur une page administrative, chaque mégaoctet inutile est une barrière pour les utilisateurs avec une connexion lente ou un forfait limité.

Certaines fonctionnalités sont cassées ou mal finies: upload de CV étrange, aperçu qui ne marche pas, champs de formulaire incohérents, écrans de chargement peu professionnels.

## Le problème SSL

Il y a aussi un problème de sécurité que l'on retrouve sur plusieurs sites publics: les certificats SSL manquants, expirés, ou invalides.

Le cadenas dans le navigateur indique que la connexion est sécurisée. Quand il manque, ou quand le navigateur affiche une alerte, les informations envoyées au site peuvent être exposées: mots de passe, matricules, informations personnelles.

Pour des sites publics qui manipulent des bulletins de paie, des informations de carrière ou des données d'identification, c'est inacceptable.

Un site qui demande aux citoyens de se connecter doit sécuriser la connexion. Ce n'est pas un luxe, c'est le minimum.

## Pourquoi c'est important

Ces sites ne sont pas des exceptions. Ils montrent une façon de penser la digitalisation.

On construit souvent pour l'administration, pas pour les citoyens. On utilise du jargon interne, des parcours compliqués, et des designs qui semblent validés par des bureaux plutôt que par des utilisateurs réels.

On ignore la fiabilité. Un site souvent hors ligne est pire qu'aucun site, parce qu'il fait perdre du temps avant de renvoyer quand même l'utilisateur vers le bureau physique.

On ignore parfois la sécurité. Demander à un citoyen de se connecter sans connexion sécurisée, c'est lui demander de faire confiance à un système qui ne protège pas correctement ses données.

Et on gaspille de l'argent. Ces plateformes coûtent cher. Quand elles ne fonctionnent pas, elles détruisent la confiance dans les prochains projets de digitalisation.

## Ce qui doit changer

Il faut parler aux utilisateurs avant de construire. Enseignants, retraités, agents publics, citoyens ordinaires: ce sont eux qui savent où se trouvent les blocages.

Il faut tester avec de vraies personnes. Avant de lancer un site, regardez cinq utilisateurs essayer de se connecter. S'ils n'y arrivent pas rapidement, le problème vient du design, pas d'eux.

Il faut construire pour le mobile et les connexions lentes. Beaucoup de Camerounais utilisent Internet sur téléphone, avec des forfaits limités. Les sites publics doivent fonctionner dans ces conditions.

Il faut garder les sites en ligne. Un service public digital doit être disponible, surtout en période de forte demande.

Il faut utiliser un langage simple, éviter le jargon, donner des exemples, et offrir des options de récupération de mot de passe.

Et il faut sécuriser toutes les connexions.

## Dernière pensée

La digitalisation est une bonne chose. Elle peut rendre l'administration plus transparente, réduire la corruption, et faire gagner du temps aux citoyens.

Mais seulement si elle est bien faite.

Aujourd'hui, beaucoup de services digitaux ajoutent de la frustration au lieu d'en retirer. Ils créent de nouvelles barrières au lieu de supprimer les anciennes. Ils exposent parfois les données des citoyens.

Tant que les utilisateurs ne seront pas au centre, la digitalisation restera surtout un mot dans les discours.

