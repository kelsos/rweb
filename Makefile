# Build entry point. Its one job beyond `go build` is stamping the version:
# Go records the commit in the build info but not the tag it sits on, so a
# plain build reports a bare SHA. `git describe` is the only thing that knows
# the tag, and it has to be passed in at link time.
#
# VERSION is overridable (`make build VERSION=v1.2.3`) for a build from a
# source archive, where there is no git to ask.
VERSION ?= $(shell git describe --tags --dirty --always 2>/dev/null)

MODULE      := github.com/kelsos/rweb
BIN         := rweb
INSTALL_DIR ?= $(HOME)/.local/bin

# An empty VERSION means no git and no override: link without the flag rather
# than stamping "", so resolveVersion falls back to the build-info revision
# instead of reporting nothing.
ifeq ($(strip $(VERSION)),)
LDFLAGS :=
else
LDFLAGS := -ldflags "-X $(MODULE)/internal/cli.version=$(VERSION)"
endif

.PHONY: build install version vet test tidy clean hooks check

## build: compile the rweb binary into the repo root
build:
	go build $(LDFLAGS) -o $(BIN) ./cmd/rweb

## install: build into a user bin under $HOME (no sudo)
install:
	@mkdir -p $(INSTALL_DIR)
	go build $(LDFLAGS) -o $(INSTALL_DIR)/$(BIN) ./cmd/rweb
	@echo "installed $(INSTALL_DIR)/$(BIN) ($(if $(VERSION),$(VERSION),from build info))"

## version: print the version a build would stamp
version:
	@echo "$(if $(VERSION),$(VERSION),(none: no git tag and no VERSION override))"

## vet: run go vet
vet:
	go vet ./...

## test: run unit tests
test:
	go test ./...

## tidy: sync go.mod/go.sum
tidy:
	go mod tidy

## check: run the full pre-commit suite (fmt check, vet, build, test)
check:
	@test -z "$$(gofmt -l .)" || { echo "gofmt needed:"; gofmt -l .; exit 1; }
	go vet ./...
	go build ./...
	go test ./...

## hooks: enable the repo git hooks (pre-commit checks)
hooks:
	git config core.hooksPath .githooks
	@echo "git hooks enabled (core.hooksPath=.githooks)"

## clean: remove build artifacts
clean:
	rm -f $(BIN)
