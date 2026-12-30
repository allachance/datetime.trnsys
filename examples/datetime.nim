## Writes `datetime.dck`, the example deck, with TRNCode, then runs it in TRNSYS with TRNRun: `nimble example`.
##
## Run it after `nimble deploy`, and commit the deck: both use the Type3800 installed in TRNSYS.
## The results are in `datetime.out`, beside the deck.

import std/[os, sequtils, strutils]

import trnrun

import ../vendor/trncode

let deck = newDeck("Type3800 example: one week")
deck.addControlCards()
deck["START"] = 0
deck["STOP"] = 168
deck["STEP"] = 0.25

let datetime = deck.addComponent("Type3800", name = "Datetime")
datetime.parameters["Mode"] = 1
datetime.parameters["Reference Year"] = 2025

# Prints every output, in columns named such as `HourOfDay`.
let
  printer = deck.addComponent("Type25c", name = "Datetime printer")
  outputs = datetime.outputs.toSeq()
printer.externalFiles[0] = "***.out"
deck.resize(printer, "Input to be printed", outputs.len)
for i, output in outputs:
  printer.inputs[i] = datetime.outputs[output]
  printer.inputs[i].initialValue = output.splitWhitespace().mapIt(it.capitalizeAscii()).join()

let problems = deck.check()
if problems.len > 0:
  quit("datetime.dck: " & problems.join("\n"))

let deckFile = deck.toDck(currentSourcePath().parentDir / "datetime.dck")
echo "wrote ", deckFile

let manager = newSimulationManager(workers = 1, stopOnError = true)
discard manager.add(deckFile)
manager.wait()
manager.close()
