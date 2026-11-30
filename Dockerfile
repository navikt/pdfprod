FROM ghcr.io/navikt/pdfgenrs:1.0.60

COPY templates /app/templates
COPY resources /app/resources
COPY data /app/data
COPY fonts /app/fonts
