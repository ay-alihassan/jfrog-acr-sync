FROM alpine:3.16

# Install necessary tools
RUN apk add --no-cache \
    curl \
    jq \
    docker-cli \
    azure-cli

# Copy sync-jfrog-images script
COPY sync-jfrog-images.sh /sync-jfrog-images.sh
RUN chmod +x /sync-jfrog-images.sh

# Set entrypoint
CMD ["/sync-jfrog-images.sh"]
