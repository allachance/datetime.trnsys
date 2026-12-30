## TRNSYS Type3800: outputs the simulation time as an Excel serial datetime and calendar values.

{.used.} # Only adds TYPE3800 to the DLL exports; nothing imports a symbol from it.

import ../../vendor/trnsys
import datetime

proc TYPE3800() {.cdecl, exportc: "TYPE3800", dynlib.} =
  ## TRNSYS entry point, called by the kernel at each simulation phase.
  # ------------------------------------------------------------
  # VERSION
  # ------------------------------------------------------------
  if getIsVersionSigningTime() != 0:
    setTypeVersion(17)
    return

  # ------------------------------------------------------------
  # END OF TIMESTEP / END OF SIMULATION
  # ------------------------------------------------------------
  # Outputs are already set during the iterations.
  if getIsLastCallOfSimulation() != 0 or getIsEndOfTimestep() != 0:
    return

  # ------------------------------------------------------------
  # INITIALIZATION
  # ------------------------------------------------------------
  if getIsFirstCallOfSimulation() != 0:
    setNumberOfParameters(2)
    setNumberOfInputs(0)
    setNumberOfDerivatives(0)
    setNumberOfOutputs(28)
    setIterationMode(1)
    setNumberStoredVariables(0, 0)
    setNumberOfDiscreteControls(0)
    return

  # ------------------------------------------------------------
  # START OF SIMULATION
  # ------------------------------------------------------------
  if getIsStartTime() != 0:
    if int(getParameterValue(1)) notin 1..2:
      foundBadParameter(1, "Fatal", "Mode must be 1 or 2")
      return

    if int(getParameterValue(2)) notin 1901..3000:
      foundBadParameter(2, "Fatal", "Reference year must be between 1901 and 3000")
      return
    # Valid parameters: fall through so the start time gets real outputs.

  # ------------------------------------------------------------
  # MAIN CODE
  # ------------------------------------------------------------
  # Parameters are read on every call because a deck may hold several Type3800 units.
  let
    mode = if int(getParameterValue(1)) == ord(smLoop): smLoop else: smAccumulate
    referenceYear = int(getParameterValue(2))
    outputs = datetimeOutputs(getSimulationTime(), getSimulationStartTime(),
      getSimulationTimeStep(), mode, referenceYear)

  setOutputValue(1, outputs.serialDate)
  setOutputValue(2, outputs.unixTimestamp)
  setOutputValue(3, outputs.year)
  setOutputValue(4, outputs.quarterOfYear)
  setOutputValue(5, outputs.season)
  setOutputValue(6, outputs.monthOfYear)
  setOutputValue(7, outputs.weekOfYear)
  setOutputValue(8, outputs.dayOfYear)
  setOutputValue(9, outputs.decimalDayOfYear)
  setOutputValue(10, outputs.dayOfMonth)
  setOutputValue(11, outputs.dayOfWeek)
  setOutputValue(12, outputs.daysInMonth)
  setOutputValue(13, outputs.isWeekend)
  setOutputValue(14, outputs.hourOfYear)
  setOutputValue(15, outputs.hourOfDay)
  setOutputValue(16, outputs.decimalHourOfDay)
  setOutputValue(17, outputs.minuteOfYear)
  setOutputValue(18, outputs.minuteOfDay)
  setOutputValue(19, outputs.minuteOfHour)
  setOutputValue(20, outputs.secondOfMinute)
  setOutputValue(21, outputs.isNewDay)
  setOutputValue(22, outputs.isNewWeek)
  setOutputValue(23, outputs.isNewMonth)
  setOutputValue(24, outputs.isNewYear)
  setOutputValue(25, outputs.hourOfSimulation)
  setOutputValue(26, outputs.dayOfSimulation)
  setOutputValue(27, outputs.monthOfSimulation)
  setOutputValue(28, outputs.yearOfSimulation)
