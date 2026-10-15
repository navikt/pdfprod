#import "/templates/tredjesidegenerator/tekstfraser.typ": tekstfraser

#let data = json("/data/tredjesidegenerator/foersteside.json")

#let lang = data.at("spraakkode", default: "nb")
#let tekst = tekstfraser.at(lang, default: tekstfraser.nb)
#let typst_lang = if lang == "kr" { "ko" } else { lang }

#let recipient = data.at("adresse", default: (:))
#let bruker = data.at("bruker", default: (:))
#let brukertype = bruker.at("brukertype", default: "")
#let brukerid = bruker.at("brukerid", default: "")
#let vedleggsliste = data.at("vedleggsliste", default: ())
#let foerstesidetype = data.at("foerstesidetype", default: "")
#let barcode_value = data.at("strekkode2", default: "")
#let barcode_text = "*" + barcode_value + "*"  // start/stop-tegn for Code39
#let new-barcode-text = "*NEW*"  // start/stop-tegn for Code39
#let dagens-dato = datetime.today().display("[day].[month].[year]")

#set document(title: data.at("overskriftstittel"))
#set text(font: ("Noto Sans Myanmar"), lang: typst_lang, size: 11pt)
#set page(
  paper: "a4",
  margin: (top: 16.9mm, bottom: 19.6mm, left: 16.9mm, right: 16.9mm),
  footer: context align(right)[
    #text(size: 9pt)[#(tekst.sidenummerering_01)(counter(page).display(), counter(page).final().at(0))]
  ],
)
#grid(
  columns: (auto, 1fr, auto),
  align: (left + horizon, center + horizon, right + horizon),
  image("/resources/NAVLogoRed.png", width: 22mm, alt: "nav-logo"),
  [
    #text(font: "New", size: 32pt, lang: "en")[#new-barcode-text]
  ],
  [
    #text(font: "New", size: 32pt, lang: "en")[#barcode_text]
  ],
)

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
]


#v(16pt)

#grid(
  columns: (1fr, 1fr),
  align: (left, top),
  [
    #tekst.mottaker_01:
    #linebreak()
    #address-block(recipient)
    #if data.at("netspostboks", default: "") != "" [
      #linebreak()
      #data.at("netspostboks")
    ]
  ],
  [
    #tekst.gjelder_01:
    #linebreak()
    #if brukertype == "PERSON" [
      FNR: #brukerid
    ] else if brukertype == "ORGANISASJON" [
      ORGNR: #brukerid
    ]
  ],
)

#v(32pt)

#if foerstesidetype == "NAV_INTERN" [
  #tekst.arkivtittel_01: #data.at("arkivtittel", default: "")
  #linebreak()
  #tekst.overskrift-tittel_01: #data.at("overskriftstittel", default: "")
] else [
  = #tekst.forsteside_overskrift_01

  == #data.at("overskrift")

  #if foerstesidetype != "LOESPOST" [
    #tekst.brukerveileding_01
    #v(16pt)

    #let vedleggsliste-komplett = if foerstesidetype != "ETTERSENDELSE" {
      (data.at("arkivtittel", default: ""),) + vedleggsliste
    } else {
      vedleggsliste
    }

    #if vedleggsliste-komplett.len() > 0 [
      == #tekst.dokumenter-overskrift_01
      #list(..vedleggsliste-komplett.map(dokument => [#dokument]))
    ]
  ]

  #v(16pt)

  == #tekst.slik-gjor-du_01
  #enum(..tekst.steg_01)
]

#v(1fr)

// signaturboks -- parameterstyrt?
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
