IMAGE ?= ghcr.io/matco/connectiq-tester:v2.11.0
DOCKER ?= docker
DEVICES ?= venu445mm vivoactive4
LOCAL_DEVICES ?= venu445mm vivoactive4
DEVICE ?= venu445mm
PRODUCTS := $(shell grep -o 'product id="[^"]*"' manifest.xml | sed 's/product id="//;s/"//')
PROJECT ?= wake-me-at
UNIT_TEST ?= 0
VERSION := $(shell cat VERSION)
PACKAGE := dist/$(PROJECT)-$(VERSION).iq
KEY := build/developer_key.der
CI_IMAGE ?= wake-me-at-ci:latest
DEST ?=

.PHONY: all build build-one stations devices clean shell dev key package test ci-image verify assets install
.PHONY: local iq publish

all: build

# Build every target device. The Connect IQ SDK lives in the container, so no
# local SDK installation is required.
build:
	@set -e; for d in $(DEVICES); do $(MAKE) --no-print-directory build-one DEVICE=$$d; done

# Standard app interface used by ../Makefile.
local:
	@for d in $(LOCAL_DEVICES); do \
		$(MAKE) --no-print-directory build-one DEVICE=$$d || exit 1; \
	done

iq: package

publish: iq
	@echo "Built $(PACKAGE); upload it through the Connect IQ developer page."

build-one: key
	$(DOCKER) run --rm --entrypoint sh \
		-v "$(CURDIR)":/work -w /work \
		-e DEVICE=$(DEVICE) \
		-e HOST_UID=$(shell id -u) -e HOST_GID=$(shell id -g) \
		$(IMAGE) -c '\
		set -e; \
		if [ ! -f build/developer_key.der ]; then \
			mkdir -p build; \
			openssl genrsa -out build/developer_key.pem 4096; \
			openssl pkcs8 -topk8 -inform PEM -outform DER \
				-in build/developer_key.pem -out build/developer_key.der -nocrypt; \
		fi; \
		mkdir -p bin; \
		monkeyc -f monkey.jungle -d "$$DEVICE" -o "bin/$(PROJECT)-$$DEVICE.prg" \
			-y build/developer_key.der -w -l 1 $(if $(filter 1,$(UNIT_TEST)),-t,); \
		chown -R "$$HOST_UID:$$HOST_GID" bin build'

# Test build: developer mode is on by default, so the seeded routes are one
# menu press away. properties.xml is restored afterwards.
dev:
	@mkdir -p build
	@set -e; \
		cp resources/settings/properties.xml build/properties.xml.bak; \
		trap 'cp build/properties.xml.bak resources/settings/properties.xml' EXIT; \
		sed -i 's|<property id="devMode" type="boolean">false</property>|<property id="devMode" type="boolean">true</property>|' resources/settings/properties.xml; \
		$(MAKE) --no-print-directory build

key: $(KEY)

$(KEY):
	@mkdir -p build
	@if [ ! -f "$(KEY)" ]; then \
		echo "Creating developer key at $(KEY)"; \
		openssl genrsa -out build/developer_key.pem 4096; \
		openssl pkcs8 -topk8 -inform PEM -outform DER \
			-in build/developer_key.pem -out "$(KEY)" -nocrypt; \
	fi

# Release package for the Connect IQ store. One .iq contains every product
# listed in manifest.xml.
package: key
	@mkdir -p dist
	$(DOCKER) run --rm --entrypoint sh \
		-v "$(CURDIR)":/work -w /work \
		-e PACKAGE="$(PACKAGE)" \
		-e HOST_UID=$(shell id -u) -e HOST_GID=$(shell id -g) \
		$(IMAGE) -c '\
		set -e; \
		mkdir -p dist; \
		monkeyc -f monkey.jungle -o "$$PACKAGE" -y build/developer_key.der -r -e; \
		chown -R "$$HOST_UID:$$HOST_GID" dist build'
	@sha256sum "$(PACKAGE)" > dist/SHA256SUMS
	@echo "Package: $(PACKAGE)"

ci-image:
	$(DOCKER) build -t $(CI_IMAGE) -f docker/ci.Dockerfile .

test: ci-image
	$(DOCKER) run --rm --entrypoint bash -v "$(CURDIR)":/work -w /work $(CI_IMAGE) scripts/ci-test-inner.sh

verify:
	@python3 tools/check_release.py

assets:
	@python3 tools/make_store_assets.py

# Copy the built .prg onto a mounted watch. DEST is the watch volume root,
# i.e. the folder containing GARMIN/.
install: build-one
	@test -n "$(DEST)" || (echo "Usage: make install DEVICE=vivoactive4 DEST=/media/user/GARMIN"; exit 1)
	@mkdir -p "$(DEST)/GARMIN/APPS"
	@cp "bin/$(PROJECT)-$(DEVICE).prg" "$(DEST)/GARMIN/APPS/$(PROJECT)-$(DEVICE).prg"
	@echo "Installed $(DEST)/GARMIN/APPS/$(PROJECT)-$(DEVICE).prg"

stations:
	python3 tools/generate_stations.py

devices:
	@echo $(PRODUCTS) | tr ' ' '\n'

clean:
	rm -rf bin dist

shell:
	$(DOCKER) run --rm -it --entrypoint sh -v "$(CURDIR)":/work -w /work $(IMAGE)
