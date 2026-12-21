NAME := stc
GIT_TAG=$(shell git describe --tags --always --dirty)
LDFLAGS=-ldflags "-s -w -X main.GitTag=$(GIT_TAG)"
# The names for signing the macOS programs of a release (.env.example): in .env, not in git.
-include .env

.PHONY: all test cross release clean

all: $(NAME)
$(NAME): *.go api/*.go
	go build -trimpath $(LDFLAGS) -o $(NAME) .

test:
	go vet ./...
	go test ./...

# The programs for all systems in dist/ (.goreleaser.yaml), unsigned, not published.
cross:
	goreleaser release --snapshot --clean

# A release, made on a Mac: all changes committed and pushed, then
#   git tag X.Y.Z && git push origin X.Y.Z && make release
# goreleaser builds the programs for all systems (.goreleaser.yaml), signs and
# notarizes the macOS ones (tools/macsign.sh) and puts them on the GitHub release.
release:
	@test -n "$(DEV_ID)" || { echo "DEV_ID is not set: copy .env.example to .env and fill it in"; exit 1; }
	@test -n "$(NOTARY_PROFILE)" || { echo "NOTARY_PROFILE is not set: copy .env.example to .env and fill it in"; exit 1; }
	@GITHUB_TOKEN="$$(gh auth token)" DEV_ID="$(DEV_ID)" NOTARY_PROFILE="$(NOTARY_PROFILE)" \
		goreleaser release --clean $(ARGS)

clean:
	rm -rf $(NAME) dist
