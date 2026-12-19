.PHONY: db down dump check evidence test open

db:
	docker compose up -d

down:
	docker compose down

dump:
	docker compose exec -T postgres pg_dump --no-owner --no-privileges --clean --if-exists --create -U postgres 'm.goloshchapov' > m.goloshchapov.sql

check:
	docker compose exec -T postgres psql -X -v ON_ERROR_STOP=1 -U postgres -d postgres -f /coursework/db/check.sql

evidence:
	docker compose exec -T postgres psql -X -v ON_ERROR_STOP=1 -U postgres -d postgres -f /coursework/db/check.sql > docs/evidence/query-results.txt && docker compose exec -T postgres psql -X -v ON_ERROR_STOP=1 -U postgres -d postgres -f /coursework/db/explain.sql > docs/evidence/explain-plans.txt

test:
	docker compose exec -T postgres psql -X -v ON_ERROR_STOP=1 -U postgres -d 'm.goloshchapov' < test.sql

open:
	docker compose exec postgres psql -X -U postgres -d 'm.goloshchapov'
reset:
	docker compose down -v
	docker compose up -d