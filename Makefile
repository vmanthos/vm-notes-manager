SHELL := /bin/sh

COMPOSE_FILE := docker-compose.tests.yml
COMPOSE := docker compose -f $(COMPOSE_FILE)

UID := $(shell id -u)
GID := $(shell id -g)

export UID
export GID

.PHONY: test-up test-down test-ps test-logs test-shell test-install test test-list test-debug test-reset-volumes test-reset-tests-lib

## Start test stack (DB + runner)
test-up:
	$(COMPOSE) up -d --build

## Stop test stack
test-down:
	$(COMPOSE) down

## Show containers status
test-ps:
	$(COMPOSE) ps -a

## Tail runner logs
test-logs:
	$(COMPOSE) logs --tail=200 wp_test_runner

## Open a shell in the runner
test-shell:
	$(COMPOSE) exec wp_test_runner sh

## Install WP core + WP tests lib + composer deps
test-install:
	$(COMPOSE) exec wp_test_runner sh -lc "./bin/install-wp-tests.sh"

## Run PHPUnit (uses phpunit.xml)
test:
	$(COMPOSE) exec wp_test_runner sh -lc "cd /app && ./vendor/bin/phpunit -c /app/phpunit.xml"

## List discovered tests
test-list:
	$(COMPOSE) exec wp_test_runner sh -lc "cd /app && ./vendor/bin/phpunit -c /app/phpunit.xml --list-tests"

## Run PHPUnit with debug output
test-debug:
	$(COMPOSE) exec wp_test_runner sh -lc "cd /app && ./vendor/bin/phpunit -c /app/phpunit.xml --debug"

## Nuke ALL volumes (DB + WP core + tests-lib) and start fresh
test-reset-volumes:
	$(COMPOSE) down -v
	$(COMPOSE) up -d --build

## Reset only the WP tests-lib volume (if it gets corrupted)
test-reset-tests-lib:
	$(COMPOSE) down
	@docker volume ls | awk '{print $$2}' | grep -E 'wp_test_wp_tests_lib$$' | xargs -r docker volume rm
	$(COMPOSE) up -d --build
