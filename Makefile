IMAGE := ghcr.io/piwi91/ci-image
HADOLINT := hadolint/hadolint:v2.17.0-alpine@sha256:4bddb3dfc0f5183dfd32ddd0d63b4371a472b1845dd967aef63bc2cd7a89a480
SHELLCHECK := koalaman/shellcheck:v0.12.0@sha256:58f379f5dc85dd049c9795f66706745f7cf9c8638f5149f4a5b87c0d42de4149
TAG ?= $(if $(GITHUB_RUN_NUMBER),$(shell date -u +%Y%m%d)-$(GITHUB_RUN_NUMBER))

.PHONY: lint check test login push hooks

lint:
	docker run --rm -i $(HADOLINT) hadolint - < Dockerfile
	docker run --rm -v "$(CURDIR):/mnt:ro" $(SHELLCHECK) tests/image.sh .githooks/pre-push

check: lint

# No cache, so a rebuild always installs the latest security updates.
test:
	docker build --platform linux/amd64 --pull --no-cache -t $(IMAGE):test .
	tests/image.sh $(IMAGE):test

login:
	@printf "%s" "$$GITHUB_TOKEN" | docker login ghcr.io -u "$$GITHUB_ACTOR" --password-stdin

# Pushes the image that "make test" built. Does not rebuild.
push:
	@test -n "$(TAG)" || { echo "Set TAG, for example: make push TAG=20260101-1"; exit 1; }
	docker tag $(IMAGE):test $(IMAGE):$(TAG)
	docker tag $(IMAGE):test $(IMAGE):latest
	docker push $(IMAGE):$(TAG)
	docker push $(IMAGE):latest

hooks:
	git config core.hooksPath .githooks
