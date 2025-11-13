FROM debian:stable-slim

# Installation des paquets nécessaires
RUN apt-get update && \
    apt-get install -y openssh-server sqlite3 sudo zip nano gcc file && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Configuration du hostname
RUN echo "matrix" > /etc/hostname

# Création d'un groupe commun et des utilisateurs
RUN groupadd matrixgroup && \
    useradd -m -g matrixgroup -s /bin/bash thomas && \
    echo "thomas:thomas" | chpasswd && \
    useradd -m -s /bin/bash trinity && \
    echo "trinity:darktrinity" | chpasswd && \
    useradd -m -g matrixgroup -s /bin/bash morpheus && \
    echo "morpheus:M0rph3uuuss" | chpasswd && \
    useradd -m -s /bin/bash neo && \
    echo "neo:neo" | chpasswd

# Création du répertoire SSH
RUN mkdir -p /run/sshd

# Création du banner SSH
RUN echo '════════════════════════════════════════' > /etc/ssh/banner && \
    echo '                                        ' >> /etc/ssh/banner && \
    echo '          Bonjour Thomas Anderson !     ' >> /etc/ssh/banner && \
    echo '                                        ' >> /etc/ssh/banner && \
    echo '════════════════════════════════════════' >> /etc/ssh/banner

# Création de la base de données SQLite avec les hash SHA1 (thomas et trinity uniquement)
RUN sqlite3 /home/thomas/users.db "CREATE TABLE users (username TEXT PRIMARY KEY, password_hash TEXT);" && \
    sqlite3 /home/thomas/users.db "INSERT INTO users VALUES ('thomas', '5488a5da8b402b299183a7c5981fbfd412e55549');" && \
    sqlite3 /home/thomas/users.db "INSERT INTO users VALUES ('trinity', '0d12bf21d1c46232f19f6bd2676fdd3669bdff78');" && \
    chown thomas:matrixgroup /home/thomas/users.db && \
    chmod 640 /home/thomas/users.db && \
    chmod 750 /home/thomas

# Création du script backup.sh
RUN echo '#!/bin/bash' > /opt/backup.sh && \
    echo 'cd /home/thomas' >> /opt/backup.sh && \
    echo '/usr/bin/zip /tmp/users_backup.zip users.db' >> /opt/backup.sh && \
    chmod +x /opt/backup.sh && \
    chown morpheus:matrixgroup /opt/backup.sh

# Création du répertoire tools et du file SUID pour neo
RUN mkdir -p /home/morpheus/tools && \
    cp /usr/bin/file /home/morpheus/tools/neofile && \
    chown neo:neo /home/morpheus/tools/neofile && \
    chmod u+s /home/morpheus/tools/neofile && \
    chown morpheus:matrixgroup /home/morpheus/tools && \
    chmod 700 /home/morpheus/tools

# Création du flag dans le répertoire de neo
RUN echo 'HacKnowledge{3sc4pe_th3_M4tR1X}' > /home/neo/flag.txt && \
    chown neo:neo /home/neo/flag.txt && \
    chmod 400 /home/neo/flag.txt

# Configuration sudo pour trinity
RUN echo 'Defaults env_keep += "LD_PRELOAD LD_LIBRARY_PATH"' > /etc/sudoers.d/trinity && \
    echo 'trinity ALL=(morpheus) NOPASSWD: /opt/backup.sh' >> /etc/sudoers.d/trinity && \
    chmod 440 /etc/sudoers.d/trinity

# Configuration SSH - seul thomas peut se connecter
RUN sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin no/' /etc/ssh/sshd_config && \
    sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config && \
    echo 'Banner /etc/ssh/banner' >> /etc/ssh/sshd_config && \
    echo 'AllowUsers thomas' >> /etc/ssh/sshd_config

# Message de bienvenue
RUN echo 'echo ""' > /etc/profile.d/welcome.sh && \
    echo 'echo "════════════════════════════════════════"' >> /etc/profile.d/welcome.sh && \
    echo 'echo "    Bienvenue $USER !"' >> /etc/profile.d/welcome.sh && \
    echo 'echo "════════════════════════════════════════"' >> /etc/profile.d/welcome.sh && \
    echo 'echo ""' >> /etc/profile.d/welcome.sh && \
    chmod +x /etc/profile.d/welcome.sh

EXPOSE 22

CMD ["/usr/sbin/sshd", "-D"]