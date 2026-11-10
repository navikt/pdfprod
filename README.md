# Pdfprod


Template repository for team dokumentløsninger, used to generate PDFs through the pdfgenrs API.


## Lokal testing

Start en docker container, eg \
colima start.\
docker context use colima \
docker compose up --watch \
curl  -fS http://localhost:8080/api/v1/genpdf/pdfprod/foersteside -o foersteside.pdf

## Henvendelser

### For Nav-ansatte
Spørsmål om appen kan stilles på #team_dokumentløsninger
