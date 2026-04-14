.PHONY: install dev lint test build check
install:
	npm ci

dev:
	npm run dev -- --host 0.0.0.0 --port 5173

lint:
	npm run lint

test:
	npm run test -- run

build:
	npm run build

check: lint test build
