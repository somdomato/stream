#!/bin/bash

# O XML do Icecast deste repo tem senhas de exemplo (hackme) e não vai para o
# servidor: o de produção é gerado pelo playbook do repo somdomato.
scp ansible/etc/liquidsoap/*.liq root@ananke:/etc/liquidsoap/
scp ansible/etc/systemd/system/liquidsoap.service root@ananke:/etc/systemd/system/
scp ansible/usr/local/bin/next-song root@ananke:/usr/local/bin/

ssh root@ananke "systemctl daemon-reload"
ssh root@ananke "systemctl restart liquidsoap"