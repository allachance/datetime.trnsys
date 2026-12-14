import std/unittest

import ../src/datetime

func at(time: float, mode = smAccumulate, year = 2025, start = 0.0, step = 1.0): array[DatetimeOutput, float] =
  datetimeOutputs(time, start, step, mode, year)

suite "Excel serial date":
  test "matches the reference simulation output":
    check at(0.25)[dtSerialDate] == 45658.010416666664
    check at(167.75)[dtSerialDate] == 45664.989583333336
    check at(8759.75)[dtSerialDate] == 46022.989583333336

  test "accumulates or loops past the reference year":
    check at(8760.0)[dtSerialDate] == 46023.0 # 2026-01-01
    check at(8760.0, smLoop)[dtSerialDate] == 45658.0 # 2025-01-01

  test "skips February 29 in leap years":
    check at(58 * 24.0, smLoop, 2024)[dtSerialDate] == 45350.0 # 2024-02-28
    check at(59 * 24.0, smLoop, 2024)[dtSerialDate] == 45352.0 # 2024-03-01
    check at(59 * 24.0, smLoop, 2100)[dtSerialDate] == 73110.0 # 2100-03-01, not a leap year

  test "absorbs float error like the calendar outputs":
    check at(59 * 24.0 - 1e-10, smLoop, 2024)[dtSerialDate] == 45352.0 # Not February 29
    check at(8760.0 - 1e-10, smLoop, 2025)[dtSerialDate] == 45658.0 # Loops, not 2026-01-01

suite "Datetime outputs":
  test "splits a time into calendar values":
    let o = at(13.5) # 2025-01-01 13:30, a Wednesday
    check o[dtSerialDate] == 45658.5625
    check o[dtUnixTimestamp] == 1735738200
    check o[dtYear] == 2025
    check o[dtQuarterOfYear] == 1
    check o[dtSeason] == 1
    check o[dtMonthOfYear] == 1
    check o[dtWeekOfYear] == 1
    check o[dtDayOfYear] == 1
    check o[dtDecimalDayOfYear] == 1.5625
    check o[dtDayOfMonth] == 1
    check o[dtDayOfWeek] == 3
    check o[dtDaysInMonth] == 31
    check o[dtIsWeekend] == 0
    check o[dtHourOfYear] == 13.5
    check o[dtHourOfDay] == 13
    check o[dtDecimalHourOfDay] == 13.5
    check o[dtMinuteOfYear] == 810
    check o[dtMinuteOfDay] == 810
    check o[dtMinuteOfHour] == 30
    check o[dtSecondOfMinute] == 0
    check o[dtHourOfSimulation] == 13.5
    check o[dtDayOfSimulation] == 1
    check o[dtMonthOfSimulation] == 1
    check o[dtYearOfSimulation] == 1

  test "labels the instant, like the serial date":
    check at(24.0)[dtDayOfMonth] == 2
    check at(24.0)[dtHourOfDay] == 0

  test "absorbs float error":
    check at(12.9999999999)[dtHourOfDay] == 13
    check at(0.1 + 0.2)[dtSecondOfMinute] == 0 # 00:18:00

  test "weekends and month ends":
    check at(3 * 24.0 + 1)[dtIsWeekend] == 1 # Saturday 2025-01-04
    let o = at(364 * 24.0 + 12) # 2025-12-31
    check o[dtQuarterOfYear] == 4
    check o[dtMonthOfYear] == 12
    check o[dtDayOfMonth] == 31
    check o[dtWeekOfYear] == 1 # ISO week 1 of 2026
    check at(58 * 24.0)[dtDaysInMonth] == 28 # February

  test "accumulates over years with real weekdays":
    let y2 = at(8760.0) # 2026-01-01, a Thursday
    check y2[dtYear] == 2026
    check y2[dtYearOfSimulation] == 2
    check y2[dtDayOfYear] == 1
    check y2[dtHourOfYear] == 0
    check y2[dtDayOfWeek] == 4
    check at(2 * 8760.0)[dtWeekOfYear] == 53 # Friday 2027-01-01 is in ISO week 53 of 2026

  test "loops within the reference year":
    let o = at(8760.0, smLoop)
    check o[dtYear] == 2025
    check o[dtYearOfSimulation] == 2
    check o[dtDayOfWeek] == 3

  test "follows the TRNSYS calendar in leap years":
    let o = at(59 * 24.0, smLoop, 2024) # TRNSYS day 60 is March 1
    check o[dtDayOfYear] == 60
    check o[dtMonthOfYear] == 3
    check o[dtDayOfMonth] == 1
    check o[dtDayOfWeek] == 4 # Weekdays never skip: Thursday, though the real 2024-03-01 is a Friday

  test "flags the first timestep inside a new period":
    check at(24.0)[dtIsNewDay] == 0 # Still the last hour of January 1
    check at(25.0)[dtIsNewDay] == 1
    check at(26.0)[dtIsNewDay] == 0
    check at(1.0)[dtIsNewDay] == 1 # The first timestep starts a day
    check at(24.25, step = 0.25)[dtIsNewDay] == 1
    check at(24.5, step = 0.25)[dtIsNewDay] == 0
    check at(5 * 24.0 + 1)[dtIsNewWeek] == 1 # Monday 2025-01-06
    check at(4 * 24.0 + 1)[dtIsNewWeek] == 0
    check at(8761.0)[dtIsNewWeek] == 0 # Thursday 2026-01-01: same week as Wednesday
    check at(8761.0, smLoop)[dtIsNewWeek] == 1 # The loop restarts weekdays
    check at(8762.0, smLoop)[dtIsNewWeek] == 0
    check at(31 * 24.0 + 1)[dtIsNewMonth] == 1 # February 1
    check at(31 * 24.0 + 2)[dtIsNewMonth] == 0
    check at(8761.0)[dtIsNewYear] == 1
    check at(8761.0, smLoop)[dtIsNewYear] == 1
    check at(8760.0)[dtIsNewYear] == 0

  test "counts from the simulation start":
    let may = at(2880.0 + 30.5, start = 2880.0) # Started on May 1
    check may[dtHourOfSimulation] == 30.5
    check may[dtDayOfSimulation] == 2
    check may[dtMonthOfSimulation] == 1
    let nextJanuary = at(8760.0 + 24, start = 2880.0)
    check nextJanuary[dtMonthOfSimulation] == 9
    check nextJanuary[dtYearOfSimulation] == 2

  test "meteorological seasons":
    const firstDays = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334]
    const seasons = [1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4, 1]
    for month in 0..11:
      let season = at(float(firstDays[month]) * 24.0 + 12)[dtSeason]
      check season == float(seasons[month])
