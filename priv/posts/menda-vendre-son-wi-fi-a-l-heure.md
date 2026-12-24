-----
title: MeNda, vendre son Wi-Fi à l'heure
slug: menda-vendre-son-wi-fi-a-l-heure
published: true
published_date: 2026-12-24 10:00:00
blurb: MeNda permet à toute personne qui a une connexion internet de vendre des pass Wi-Fi. La décision la plus importante a été d'arrêter de donner des ordres au routeur.
language: fr
translation_key: menda-case-study
tags: menda, case-study, wifi, elixir, ash, cameroon
-----

Bonjour à tous,

[MeNda](https://mendawifi.com) permet à ceux qui ont une connexion internet de vendre des pass Wi-Fi autour d'eux. Un bar, une mini-cité ou quelqu'un qui a Starlink dans un quartier fixe ses prix. Le client choisit un pass sur son téléphone et reçoit un code. Les codes peuvent aussi être imprimés et vendus en espèces.

![La bannière de MeNda avec un pass Wi-Fi d'une journée](/images/products/menda.jpg)

## Le problème

Vendre du Wi-Fi avec des tickets en papier, ça marche. Mais il faut quelqu'un pour les vendre, et quelqu'un pour compter. Le faire correctement demande un serveur, un compte de paiement, une page de connexion et un routeur bien configuré. C'est beaucoup pour le propriétaire d'un petit bar.

## Arrêter de donner des ordres au routeur

La première version de MeNda servait un seul opérateur et un seul routeur MikroTik. À chaque code vendu, MeNda se connectait au routeur pour y créer un utilisateur.

Cela marchait, jusqu'au moment où je me suis demandé ce qui se passe quand le routeur est hors ligne. La vente existe dans MeNda, mais le routeur n'en sait rien. Il a fallu une file d'attente, puis de nouveaux essais, puis un outil pour comparer les deux côtés et réparer les différences. Tout ce code existait parce que la vérité se trouvait à deux endroits.

J'ai donc inversé les rôles. Aujourd'hui, c'est le routeur qui pose la question. Quand un client tape son code, le routeur demande à MeNda si cette personne peut se connecter, à quelle vitesse et pour combien de temps. Le protocole s'appelle RADIUS. Il est ancien, et beaucoup de marques de routeurs le comprennent.

J'ai pu supprimer la connexion au routeur, la file d'attente et l'outil de réparation. Cela a aussi ouvert la porte à d'autres marques. MikroTik est pris en charge aujourd'hui, TP-Link Omada et Ubiquiti UniFi sont en bêta.

## Les décisions qui ont compté

**C'est le routeur qui appelle.** Chaque routeur ouvre un tunnel WireGuard vers MeNda. Le propriétaire n'a besoin ni d'adresse publique, ni d'intervention de son fournisseur d'accès.

**Deux propriétaires ne se mélangent jamais.** Chaque donnée appartient à un opérateur, et la base de données refuse elle-même un lien entre les données de deux opérateurs. Un code acheté chez l'un n'ouvre pas le Wi-Fi de l'autre.

**Un paiement inconnu n'est pas un paiement échoué.** Quand le service de paiement ne répond pas, MeNda ne devine pas. Il redemande, puis montre le cas à une personne si rien ne devient clair.

**Suspendre un propriétaire ne punit pas ses clients.** Les ventes s'arrêtent, mais ceux qui ont déjà payé restent connectés.

## Sous le capot

MeNda est construit avec Elixir, Ash et Phoenix LiveView, avec FreeRADIUS et WireGuard pour le réseau, le tout sur un seul serveur. Le prix de cette simplicité est connu : si le serveur s'arrête, les personnes déjà connectées restent en ligne, mais les nouvelles connexions doivent attendre.

Si vous avez une connexion à partager, allez voir [mendawifi.com](https://mendawifi.com).
