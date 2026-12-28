FROM alpine:3.24@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf

ENV VARNISH_CACHE_SIZE=128m \
    BACKEND_PORT=80

WORKDIR /opt

COPY varnish.vcl start ./

RUN apk upgrade --no-cache && apk add --no-cache varnish && \
    chmod 0755 start && chmod 0644 varnish.vcl

CMD ["./start"]

EXPOSE 80
