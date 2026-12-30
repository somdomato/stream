# Atualiza a stream (Liquidsoap) na VPS. Uso: make <alvo>
#
# Só o somdomato.liq sai deste repo; Icecast, Nginx e units do systemd são do
# playbook do repo somdomato (ver ansible/playbook.yml).

STREAM_HOST ?= tyche
STREAM_PORT ?= 2200
export STREAM_HOST STREAM_PORT

SSH   = ssh -p "$$STREAM_PORT" "root@$$STREAM_HOST"
UNITS = somdomato-icecast somdomato-liquidsoap

.DEFAULT_GOAL := help
.PHONY: help lint check update restart status logs

help: ## Mostra esta ajuda
	@awk 'BEGIN {FS = ":.*## "} /^[a-z-]+:.*## / {printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

lint: ## Confere a sintaxe do playbook e dos scripts
	@for f in scripts/*.sh; do bash -n "$$f" || exit 1; done
	@./scripts/ansible.sh --syntax-check

# Sem --diff de propósito: ele imprimiria as senhas do somdomato.liq.
check: lint ## Simula a atualização (não altera nada na VPS)
	@./scripts/ansible.sh --check

update: lint ## Atualiza os arquivos na VPS (reinicia o Liquidsoap só se mudaram)
	@./scripts/ansible.sh

restart: ## Reinicia o Liquidsoap (interrompe as rádios por alguns segundos)
	@$(SSH) systemctl restart somdomato-liquidsoap

status: ## Mostra o estado do Icecast e do Liquidsoap
	@$(SSH) systemctl --no-pager --lines=0 status $(UNITS)

logs: ## Acompanha os logs do Icecast e do Liquidsoap (Ctrl+C sai)
	@$(SSH) journalctl -f -n 50 $(addprefix -u ,$(UNITS))
