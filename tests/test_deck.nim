## Runs decks in TRNSYS, which loads the installed Type3800: run `nimble deploy` first.
## `nimble test` writes the valid deck before each run, with `write_deck.nim`: git ignores it.
## The trnrun library downloads its own executables on first use.

import std/[math, os, strformat, strutils, tables, times, unittest]

import trnrun

const
  TrnExe = "C:/TRNSYS18/Exe/TrnEXE64.exe"
  InstalledDll = "C:/TRNSYS18/UserLib/ReleaseDLLs/datetime.dll"
  TestsDir = currentSourcePath().parentDir
  BuiltDll = TestsDir.parentDir / "build/dll/ReleaseDLLs/datetime.dll"
  DllSources = ["src/types.nim", "src/datetime/type3800.nim", "src/datetime/datetime.nim",
    "vendor/trnsys.nim"]
  DeckDir = TestsDir / "dck"
  ValidDeck = DeckDir / "test_deck.dck"
  RunsDir = TestsDir.parentDir / "build" / "tests" ## For the bad decks.

  Times = [1416.5, 1477.5, 1512.5, 8760.5]
  ## Worked out by hand, for a start on 2024-02-28: the outputs at each of `Times`, then at the
  ## last one in Mode 2. The modes only differ past the year end.
  ## The dates are Mar 1 00:30, Mar 3 13:30 (a Saturday), Mar 5 00:30 (a Monday), and Jan 1 00:30.
  Expected = {
    "ExcelTimestamp": [45352 + 0.5/24, 45354.5625, 45356 + 0.5/24, 45658 + 0.5/24, 45292 + 0.5/24],
    "UnixTimestamp": [1709253000.0, 1709472600, 1709598600, 1735691400, 1704069000],
    "Year": [2024.0, 2024, 2024, 2025, 2024],
    "QuarterOfYear": [1.0, 1, 1, 1, 1],
    "Season": [2.0, 2, 2, 1, 1],
    "MonthOfYear": [3.0, 3, 3, 1, 1],
    "WeekOfYear": [9.0, 9, 10, 1, 1],
    "DayOfYear": [60.0, 62, 64, 1, 1],
    "DecimalDayOfYear": [60 + 0.5/24, 62.5625, 64 + 0.5/24, 1 + 0.5/24, 1 + 0.5/24],
    "DayOfMonth": [1.0, 3, 5, 1, 1],
    "DayOfWeek": [4.0, 6, 1, 2, 1],
    "DaysInMonth": [31.0, 31, 31, 31, 31],
    "IsWeekend": [0.0, 1, 0, 0, 0],
    "HourOfYear": [1416.5, 1477.5, 1512.5, 0.5, 0.5],
    "HourOfDay": [0.0, 13, 0, 0, 0],
    "DecimalHourOfDay": [0.5, 13.5, 0.5, 0.5, 0.5],
    "MinuteOfYear": [84990.0, 88650, 90750, 30, 30],
    "MinuteOfDay": [30.0, 810, 30, 30, 30],
    "MinuteOfHour": [30.0, 30, 30, 30, 30],
    "SecondOfMinute": [0.0, 0, 0, 0, 0],
    "IsNewDay": [1.0, 0, 1, 1, 1],
    "IsNewWeek": [0.0, 0, 1, 0, 1],
    "IsNewMonth": [1.0, 0, 0, 1, 1],
    "IsNewYear": [0.0, 0, 0, 1, 1],
    "HourOfSimulation": [24.5, 85.5, 120.5, 7368.5, 7368.5],
    "DayOfSimulation": [2.0, 4, 6, 308, 308],
    "MonthOfSimulation": [2.0, 2, 2, 12, 12],
    "YearOfSimulation": [1.0, 1, 1, 2, 2],
  }

proc run(deckFile: string): Simulation =
  ## Runs a deck to its end; its outcome and fatals are shown if the calling test fails.
  let daemon = newDaemon(workers = 1)
  defer: daemon.close()
  let settings = SimulationSettings(
    trnexePath: some(TrnExe),
    watchTimeout: some(120_000),
    killOnTimeout: some(true))
  result = daemon.wait(daemon.add(deckFile, settings))

  checkpoint &"{deckFile}: {result.trnrunStatus} {result.trnrunMessage} {result.error}"
  for line in result.diagnostics:
    checkpoint line
  for log in result.logs:
    if log.severity == sevFatal:
      checkpoint &"Fatal from unit {log.unitId}, type {log.typeId}: {log.message} {log.information}"

proc writeDeck(name: string, mode, referenceYear: int): string =
  ## Writes a deck with one Type3800, as unit 2, and returns its path.
  createDir RunsDir
  result = RunsDir / name & ".dck"
  writeFile result, &"""
VERSION 18
SIMULATION 0 24 1
UNIT 2 TYPE 3800 Datetime
PARAMETERS 2
{mode} {referenceYear}
END
"""

proc readPrinter(path: string): Table[float, Table[string, float]] =
  ## Reads a Type25 output file: the values by time, then by column name.
  result = initTable[float, Table[string, float]]()
  var names: seq[string] = @[]
  for line in lines(path):
    let cells = line.splitWhitespace()
    if names.len == 0:
      names = cells
    elif cells.len > 0:
      var row = initTable[string, float]()
      for i, cell in cells:
        row[names[i]] = parseFloat(cell)
      result[row["TIME"]] = row

template checkBadParameter(deckFile, problem: string) =
  ## Type3800 must report `problem` as the only fatal.
  ## A template, because a `check` failing inside a proc does not mark the test as failed.
  let sim = run(deckFile)
  check sim.succeeded == some(false)
  check sim.fatals == 1
  for log in sim.logs:
    if log.severity == sevFatal:
      check log.unitId == some(2)
      check log.typeId == some(3800)
      check problem in log.information.get("")

suite "TRNSYS deck":
  test "the installed Type3800 is up to date":
    checkpoint "Run `nimble deploy`: the other tests would run an old Type3800"
    require fileExists(BuiltDll) and fileExists(InstalledDll)
    for source in DllSources:
      checkpoint source
      check getLastModificationTime(TestsDir.parentDir / source) <= getLastModificationTime(BuiltDll)
    check sameFileContent(BuiltDll, InstalledDll)

  test "runs without errors and prints the expected value of every output":
    let sim = run(ValidDeck)
    require sim.succeeded == some(true)
    check sim.fatals == 0
    let
      accumulate = readPrinter(DeckDir / "test_deck_accumulate.out")
      loop = readPrinter(DeckDir / "test_deck_loop.out")
    check accumulate[Times[0]].len == Expected.len + 1 # And TIME.
    for (name, values) in Expected:
      for i, time in Times:
        checkpoint &"{name} at {time}"
        check almostEqual(accumulate[time][name], values[i])
        check almostEqual(loop[time][name], values[if i == Times.high: i + 1 else: i])

  test "rejects an unknown mode":
    checkBadParameter(writeDeck("bad_mode", 3, 2025), "Mode must be 1 or 2")

  test "rejects a reference year out of range":
    checkBadParameter(writeDeck("bad_year", 1, 1900), "Reference year must be between 1901 and 3000")
