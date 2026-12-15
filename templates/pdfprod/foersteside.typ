#import "/templates/pdfprod/tekstfraser.typ": tekstfraser

#let data = json("/data/pdfprod/foersteside.json")

#let lang = data.at("spraakkode", default: "nb")
#let tekst = tekstfraser.at(lang, default: tekstfraser.nb)
#let typst_lang = if lang == "kr" { "ko" } else { lang }

#let recipient = data.at("adresse", default: (:))
#let bruker = data.at("bruker", default: (:))
#let brukertype = bruker.at("brukertype", default: "")
#let brukerid = bruker.at("brukerid", default: "")
#let vedleggsliste = data.at("vedleggsliste", default: ())
#let ukjent-bruker-personinfo = data.at("ukjentBrukerPersoninfo", default: "")
#let foerstesidetype = data.at("foerstesidetype", default: "")
#let barcode_value = data.at("strekkode2", default: "")
#let new-barcode-text = "*NEW*"  // start/stop-tegn for Code39
#let barcode-right-offset = 12mm
#let barcode-left-offset = 4mm
#let dagens-dato = datetime.today().display("[day].[month].[year]")
// Spacing fra designspec (px) konvertert til pt (1px = 0.75pt)
#let spacing-under-h1 = 19.5pt
#let spacing-under-h234 = 4.5pt
#let spacing-body-to-h234 = 19.5pt
#let spacing-before-signature = 24pt

#set document(title: data.at("overskriftstittel"))

#set text(font: ("Source Sans 3"), lang: typst_lang, size: 11pt, weight: "regular")
#set par(leading: 5pt) // Brødtekst: 11/16
#show heading.where(level: 1): set text(size: 16pt, weight: "bold", tracking: 0.3pt)
#show heading.where(level: 1): set par(leading: 4pt) // 16/20
#show heading.where(level: 2): set text(size: 13pt, weight: "bold", tracking: 0.25pt)
#show heading.where(level: 2): set par(leading: 3pt) // 13/16
#show heading.where(level: 3): set text(size: 12pt, weight: "bold", tracking: 0.2pt)
#show heading.where(level: 3): set par(leading: 4pt) // 12/16
#show heading.where(level: 4): set text(size: 11pt, weight: "bold", tracking: 0.1pt)
#show heading.where(level: 4): set par(leading: 5pt) // 11/16
#set page(
  paper: "a4",
  margin: (top: 12.7mm, bottom: 26.1mm, left: 22.6mm, right: 22.6mm),
  footer: context align(right)[
  #if foerstesidetype != "NAV_INTERN" [
    #text(size: 9pt, weight: "regular")[#(tekst.sidenummerering_01)(counter(page).display(), counter(page).final().at(0))]
    ]
  ],
)
#grid(
  columns: (auto, 1fr, auto),
  align: (left + horizon, center + horizon, right + horizon),
  image("/resources/NAVLogoRed.png", height: 24pt, alt: "nav-logo"),
  [
    #move(dx: barcode-left-offset)[#text(font: "New", size: 42pt, lang: "en")[#new-barcode-text]]
  ],
  [
  #move(dx: barcode-right-offset)[#text(font: "New", size: 42pt, lang: "en")[#barcode_value]
  ]],
)

#v(16pt)

#let address-block(person) = [
  #person.at("adresselinje1", default: "")
  #if person.at("adresselinje2", default: "") != "" [
    #linebreak()
    #person.at("adresselinje2")
  ]
  #if person.at("adresselinje3", default: "") != "" [
    #linebreak()
    #person.at("adresselinje3")
  ]
  #if person.at("postnummer", default: "") != "" or person.at("poststed", default: "") != "" [
    #linebreak()
    #person.at("postnummer", default: "") #person.at("poststed", default: "")
  ]
  #linebreak()
  Norge / Norway
]

#grid(
  columns: (2fr, 1fr),
  align: (left, top),
  [
    #text(size: 9pt)[#tekst.mottaker_01:]
    #linebreak()
    #linebreak()
    #address-block(recipient)
  ],
  [
    #text(size: 9pt)[#tekst.gjelder_01:]
    #linebreak()
    #linebreak()
    #if brukertype == "PERSON" [
      FNR: #brukerid
    ] else if brukertype == "ORGANISASJON" [
      ORGNR: #brukerid
    ]
    #linebreak()
    #linebreak()
    #linebreak()
    REF: #data.at("lopenummer")
  ],
)

#v(32pt)

#if foerstesidetype == "NAV_INTERN" [
  #data.at("arkivtittel", default: "")
  #linebreak()
  #data.at("overskriftstittel", default: "")
] else [
  = #tekst.forsteside_overskrift_01

  == #data.at("overskrift")
  #v(spacing-under-h234)

  #if foerstesidetype != "LOESPOST" [
    #tekst.brukerveileding_01
    #v(spacing-body-to-h234)

    #let vedleggsliste-komplett = if foerstesidetype != "ETTERSENDELSE" {
      (data.at("arkivtittel", default: ""),) + vedleggsliste
    } else {
      vedleggsliste
    }

    #if vedleggsliste-komplett.len() > 0 [
      == #tekst.dokumenter-overskrift_01
      #v(spacing-under-h234)
      #list(..vedleggsliste-komplett.map(dokument => [#dokument]))
    ]
  ]

  #v(spacing-body-to-h234)

  == #tekst.slik-gjor-du_01
  #v(spacing-under-h234)
  #enum(..tekst.steg_01)
]

#if foerstesidetype != "NAV_INTERN" [
  #v(1fr)

  #if ukjent-bruker-personinfo != "" [
    #ukjent-bruker-personinfo
  ]

  #v(spacing-before-signature)

  // signaturboks
  #box(
    width: 100%,
    stroke: 0.5pt,
    inset: 12pt,
  )[
    #grid(
      columns: (1fr, 1fr),
      align: (left, left),
      [
        #linebreak()
        #dagens-dato
        #linebreak()
        #tekst.dato_01
      ],
      [
        #linebreak()
        #line(length: 100%, stroke: (dash: "dotted"))
        #tekst.underskrift_01
      ],
    )
  ]
]
