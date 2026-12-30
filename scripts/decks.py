"""Write the example and test decks: `nimble decks`.

Run it after `nimble deploy`, and commit the decks: TRNCode reads the proforma installed in TRNSYS Studio.
"""

from pathlib import Path

import trncode

ROOT = Path(__file__).parents[1]


def add_datetime(deck: trncode.Deck, name: str, mode: int, reference_year: int, output_file: str) -> None:
    """Add a Type3800, and a printer of all its outputs with columns named such as `HourOfDay`."""
    datetime = deck.add_component("Type3800", name=name)
    datetime.parameters["Mode"] = mode
    datetime.parameters["Reference Year"] = reference_year

    printer = deck.add_component("Type25c", name=f"{name} printer")
    printer.external_files[0] = output_file
    outputs = list(datetime.outputs)
    deck.resize(printer, "Input to be printed", len(outputs))
    for i, output in enumerate(outputs):
        printer.inputs[i] = datetime.outputs[output]
        printer.inputs[i].initial_value = output.title().replace(" ", "")  # the column label


def write(deck: trncode.Deck, path: Path, start: float, stop: float, step: float) -> None:
    deck["START"], deck["STOP"], deck["STEP"] = start, stop, step
    if problems := trncode.check(deck):
        raise SystemExit(f"{path}: {problems}")
    print("wrote", deck.to_dck(path))


example = trncode.Deck("Type3800 example: one week")
example.add_control_cards()
add_datetime(example, "Datetime", 1, 2025, "***.out")
write(example, ROOT / "Examples" / "datetime.dck", start=0, stop=168, step=0.25)

# From February 28 of a leap year to past the year end, where the two modes diverge.
test = trncode.Deck("Type3800 test: both modes")
test.add_control_cards()
add_datetime(test, "Accumulate", 1, 2024, "***_accumulate.out")
add_datetime(test, "Loop", 2, 2024, "***_loop.out")
write(test, ROOT / "tests" / "test_datetime.dck", start=1392, stop=8784, step=0.5)
