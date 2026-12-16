# Pdfprod


Dokumentmaler for team dokumentløsninger. Brukes for generering av PDFer til førstesidegenerator med pdfgenrs. 


## Lokal testing

Start en docker container, eg \
colima start.\
docker context use colima \
docker compose up --watch \
curl  -fS http://localhost:8080/api/v1/genpdf/pdfprod/foersteside -o foersteside.pdf

## Henvendelser

### For Nav-ansatte
Spørsmål om appen kan stilles på #team_dokumentløsninger
