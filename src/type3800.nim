## TRNSYS Type3800: outputs the simulation time as an Excel serial datetime and calendar values.

import bindings/trnsys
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
    setNumberOfOutputs(cint(DatetimeOutput.high.ord + 1))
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
  # RE-READ PARAMETERS
  # ------------------------------------------------------------
  if getIsReReadParameters() != 0:
    discard

  # ------------------------------------------------------------
  # MAIN CODE
  # ------------------------------------------------------------
  # Parameters are read on every call because a deck may hold several Type3800 units.
  let
    mode = if int(getParameterValue(1)) == ord(smLoop): smLoop else: smAccumulate
    referenceYear = int(getParameterValue(2))
    outputs = datetimeOutputs(getSimulationTime(), getSimulationStartTime(),
      getSimulationTimeStep(), mode, referenceYear)

  for output, value in outputs:
    setOutputValue(cint(ord(output) + 1), value)
