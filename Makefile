SHELL := /bin/bash
commands := setup start stop status diagnose
.PHONY: help $(commands) health test evidence cleanup
help:
	@echo 'make setup start stop status health diagnose test evidence'
	@echo 'make cleanup CONFIRM=yes    removes lab containers and network'
	@echo 'bash scripts/simulate-incident.sh INC-001   (001 through 006)'
$(commands):
	@bash scripts/$@.sh
health:
	@bash scripts/health-check.sh
test:
	@bash scripts/run-tests.sh
evidence:
	@bash scripts/collect-evidence.sh
cleanup:
	@bash scripts/cleanup.sh $(if $(filter yes,$(CONFIRM)),--confirm)
