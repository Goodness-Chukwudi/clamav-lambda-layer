.PHONY: all build zip publish clean

LAYER_NAME := clamav
REGION := eu-north-1
RUNTIME := nodejs24.x
ZIP_FILE := clamav-layer.zip

all: build zip

# Build Docker image
build:
	docker build -t clamav-layer-builder .

# Run build.sh to create Lambda layer zip
zip:
	./build.sh

# Publish Lambda layer to AWS
publish: zip
	aws lambda publish-layer-version \
		--layer-name $(LAYER_NAME) \
		--zip-file fileb://$(ZIP_FILE) \
		--region $(REGION) \
		--compatible-runtimes $(RUNTIME)

# Remove build artifacts
clean:
	rm -f $(ZIP_FILE)
