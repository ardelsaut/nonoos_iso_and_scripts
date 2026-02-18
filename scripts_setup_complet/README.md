## À faire :
enable multilib
install offline
connexion au nas

## Comment ça marche :

### Racine du dossier :

#### Fichier : creation_basique_iso.sh :

- script pour lancer la build de l'iso
- il source le fichier config.sh pour les variables comme : WORKING_DIR; PROFILE_SRC; CUSTOM_PROFILE; OUT_DIR; WORK_DIR; MOTD_FILE
- il installe les dépendances archiso nécessaires
- il copie le dossier releng défaut de arch
- il lance 1 par 1 les scripts de personalisation dans le dossier 1_scripts_live_iso

#### Dossier : 1_scripts_live_iso :

- 1_custom_motd_message.sh : Modification du message d'entête lors de la première connexion au live iso

## Prérequis : 
- Base archlinux  
- Internet
- Droits `sudo`

## Personnalisation effectuée :
- Personalisation de MOTD pour message d'accueil.
- creation de user via user_configuration.json
- copie des scripts postinstall dans user_configuration.json
- alias dans zsh pour la custom commande d'installation
- accès ssh a root en live par création de password
- installation du DE xfce4 pour le root live user
- Copie des scripts post-install dans /opt/nonoos


## Scripts post-install
- Installation de multilib
- Installation sshfs
- Installtion VSCodium
- Installtion Thunderbird
- Installatiion alacritty
- Installation virt manager
- Installation Vivaldi
- Installation Zapzap
- Installation audacity
- Installation discord
- Installation synollogy drive
- Installation Obsidian
- Installation Gimp
- Installation Bluetooth
- Installation wifi
- Installation flameshot
- Installation mpv
- Installation nas
- Installation xfce4
- Installation plasma
- Installation hyprland
- Installation bspwm