PYTHON ?= python3
MOLECULE ?= molecule
ANSIBLE_LINT ?= ansible-lint
YAMLLINT ?= yamllint

SCENARIOS := default debian12 debian13 rocky9 alma9 opensuse_leap16

.PHONY: help lint lint-yaml lint-ansible syntax test \
        test-ubuntu test-debian12 test-debian13 test-rocky9 test-alma9 \
        test-opensuse clean

help:
	@echo "Available targets:"
	@echo "  lint              Run Yamllint and Ansible Lint"
	@echo "  syntax            Run Molecule syntax checks for all scenarios"
	@echo "  test              Run all Molecule scenarios"
	@echo "  test-ubuntu       Run Ubuntu 24.04 Molecule scenario"
	@echo "  test-debian12     Run Debian 12 Molecule scenario"
	@echo "  test-debian13     Run Debian 13 Molecule scenario"
	@echo "  test-rocky9       Run Rocky Linux 9 Molecule scenario"
	@echo "  test-alma9        Run AlmaLinux 9 Molecule scenario"
	@echo "  test-opensuse     Run experimental openSUSE Leap 16.1 scenario"
	@echo "  clean             Destroy Molecule instances for all scenarios"

lint: lint-yaml lint-ansible

lint-yaml:
	$(YAMLLINT) -c .config/yamllint.yml .

lint-ansible:
	$(ANSIBLE_LINT) -c .config/ansible-lint.yml .

syntax:
	@set -e; for scenario in $(SCENARIOS); do \
		echo "==> Molecule syntax: $$scenario"; \
		$(MOLECULE) syntax -s "$$scenario"; \
	done

test: test-ubuntu test-debian12 test-debian13 test-rocky9 test-alma9 test-opensuse

test-ubuntu:
	$(MOLECULE) test -s default

test-debian12:
	$(MOLECULE) test -s debian12

test-debian13:
	$(MOLECULE) test -s debian13

test-rocky9:
	$(MOLECULE) test -s rocky9

test-alma9:
	$(MOLECULE) test -s alma9

test-opensuse:
	$(MOLECULE) test -s opensuse_leap16

clean:
	@set -e; for scenario in $(SCENARIOS); do \
		echo "==> Molecule destroy: $$scenario"; \
		$(MOLECULE) destroy -s "$$scenario"; \
	done
