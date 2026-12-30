## Writes `dck/test_deck.dck`, the deck that `test_deck.nim` runs, with TRNCode: `nimble test` runs it first.
##
## Git ignores the deck. Run `nimble deploy` first: TRNCode reads the proforma installed in TRNSYS Studio.
## Its name does not start with `t`, or `nimble test` would run it as a test.

import std/[os, sequtils, strutils]

import ../vendor/trncode

const DeckDir = currentSourcePath().parentDir / "dck"

# From February 28 of a leap year to past the year end, where the two modes diverge.
let deck = newDeck("Type3800 test: both modes")
deck.addControlCards()
deck["START"] = 1392
deck["STOP"] = 8784
deck["STEP"] = 0.5

for (name, mode, path) in [("Accumulate", 1, "***_accumulate.out"), ("Loop", 2, "***_loop.out")]:
  let datetime = deck.addComponent("Type3800", name = name)
  datetime.parameters["Mode"] = mode
  datetime.parameters["Reference Year"] = 2024

  # Prints every output, in columns named such as `HourOfDay`, which `test_deck.nim` reads.
  let
    printer = deck.addComponent("Type25c", name = name & " printer")
    outputs = datetime.outputs.toSeq()
  printer.externalFiles[0] = path
  deck.resize(printer, "Input to be printed", outputs.len)
  for i, output in outputs:
    printer.inputs[i] = datetime.outputs[output]
    printer.inputs[i].initialValue = output.splitWhitespace().mapIt(it.capitalizeAscii()).join()

let problems = deck.check()
if problems.len > 0:
  quit("test_deck.dck: " & problems.join("\n"))

createDir DeckDir
echo "wrote ", deck.toDck(DeckDir / "test_deck.dck")
