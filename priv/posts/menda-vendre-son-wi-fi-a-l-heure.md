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

![La bannière de MeNda avec un pass Wi-Fi d'une journée](/images/products/menda.jpg){:width="960" height="504" fetchpriority="high"}

## Le problème

Vendre du Wi-Fi avec des tickets en papier, ça marche. Mais il faut quelqu'un pour les vendre, et quelqu'un pour compter. Le faire correctement demande un serveur, un compte de paiement, une page de connexion et un routeur bien configuré. C'est beaucoup pour le propriétaire d'un petit bar.

## Ce que fait MeNda

**Pour le client**

- Choisir un pass sur son téléphone, payer par Mobile Money et recevoir un code.
- Revenir avec le même appareil sans retaper le code.
- Voir sur une page de suivi quand le pass se termine et combien de données il reste.

**Pour le propriétaire**

- Fixer les prix, les durées, les vitesses et les limites de données.
- Imprimer un lot de codes à vendre en espèces.
- Laisser des revendeurs vendre des codes à partir d'un solde prépayé, avec une commission sur chaque vente.
- Voir qui est connecté en ce moment, et couper une session si nécessaire.
- Recevoir un e-mail quand un routeur est hors ligne.
- Recevoir l'argent des ventes en ligne sur un numéro Mobile Money, avec un versement automatique chaque matin.

Quelqu'un a déjà payé un pass avec son propre argent. Pour moi, cela vaut plus que n'importe quelle démonstration.

## Arrêter de donner des ordres au routeur

La première version de MeNda servait un seul opérateur et un seul routeur MikroTik. À chaque code vendu, MeNda se connectait au routeur pour y créer un utilisateur.

Cela marchait, jusqu'au moment où je me suis demandé ce qui se passe quand le routeur est hors ligne. La vente existe dans MeNda, mais le routeur n'en sait rien. Il a fallu une file d'attente, puis de nouveaux essais, puis un outil pour comparer les deux côtés et réparer les différences. Tout ce code existait parce que la vérité se trouvait à deux endroits.

J'ai donc inversé les rôles. Aujourd'hui, c'est le routeur qui pose la question. Quand un client tape son code, le routeur demande à MeNda si cette personne peut se connecter, à quelle vitesse et pour combien de temps. Le protocole s'appelle RADIUS. Il est ancien, et beaucoup de marques de routeurs le comprennent.

J'ai pu supprimer la connexion au routeur, la file d'attente et l'outil de réparation. Cela a aussi ouvert la porte à d'autres marques. MikroTik est pris en charge aujourd'hui, TP-Link Omada et Ubiquiti UniFi sont en bêta.

## Ce qui se passe quand vous tapez un code

FreeRADIUS parle le protocole avec le routeur. La décision, elle, est prise en Elixir. La voici, un peu simplifiée :

```elixir
def authorize(request) do
  with {:ok, router} <- router_for(request.nas_ip),
       {:ok, code} <- find_code(router, request.username),
       :ok <- allowed?(code),
       :ok <- not_in_use(router, code, request.device) do
    {:accept, speed_and_time_left(router, code)}
  else
    {:error, reason} -> {:reject, reason}
  end
end
```

Chaque ligne peut dire non, et chaque refus a sa raison : routeur inconnu, code inconnu, code expiré, données épuisées, code déjà utilisé sur un autre appareil. La page de connexion peut donc expliquer le problème, au lieu de dire seulement « code invalide ».

Le code est cherché uniquement parmi ceux du propriétaire du routeur. Un code acheté ailleurs n'est pas refusé par une règle spéciale. Il n'existe tout simplement pas à cet endroit.

Un détail est facile à rater. Quand faut-il démarrer le compteur d'un pass d'une heure ? Pas à la vente, car le client se connectera peut-être demain. Pas non plus quand le routeur pose sa question, car FreeRADIUS vérifie le mot de passe après la réponse de MeNda, et la connexion peut encore échouer. Le compteur démarre au premier message qui confirme que la session est vraiment ouverte.

## Les décisions qui ont compté

**C'est le routeur qui appelle.** Chaque routeur ouvre un tunnel WireGuard vers MeNda. Le propriétaire n'a besoin ni d'adresse publique, ni d'intervention de son fournisseur d'accès.

**Deux propriétaires ne se mélangent jamais.** Chaque donnée appartient à un opérateur, et la base de données refuse elle-même un lien entre les données de deux opérateurs. Avec Ash, il suffit d'une option sur chaque référence :

```elixir
references do
  reference :plan, match_with: [operator_id: :operator_id]
  reference :batch, match_with: [operator_id: :operator_id]
end
```

Un code imprimé ne peut être lié qu'à une offre du même opérateur. Si je fais une erreur dans le code un jour, PostgreSQL l'arrêtera.

**Un paiement inconnu n'est pas un paiement échoué.** La confirmation du service de paiement peut arriver en retard, ou ne jamais arriver. MeNda pose donc aussi la question lui-même, en attendant un peu plus à chaque fois :

```elixir
# Secondes avant chaque question, environ dix minutes en tout
@delays [10, 20, 40, 80, 160, 290]
```

Ensuite, le paiement est marqué « sans réponse », ce qui n'est pas la même chose que « refusé ». Si la confirmation arrive plus tard, le client reçoit quand même son code.

**Un solde ne peut pas être versé deux fois.** Avant de payer un propriétaire, MeNda pose un verrou dans PostgreSQL pour ce propriétaire. Deux clics sur « Retirer maintenant » ouvrent un seul versement, pas deux.

**Suspendre un propriétaire ne punit pas ses clients.** Les ventes s'arrêtent, mais ceux qui ont déjà payé restent connectés.

## Sous le capot

MeNda est construit avec Elixir, Ash et Phoenix LiveView, avec FreeRADIUS et WireGuard pour le réseau, le tout sur un seul serveur. Le prix de cette simplicité est connu : si le serveur s'arrête, les personnes déjà connectées restent en ligne, mais les nouvelles connexions doivent attendre.

Si vous avez une connexion à partager, allez voir [mendawifi.com](https://mendawifi.com).
