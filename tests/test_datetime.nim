import std/unittest

import ../src/datetime/datetime

func at(time: float, mode = smAccumulate, year = 2025, start = 0.0, step = 1.0): DatetimeOutputs =
  datetimeOutputs(time, start, step, mode, year)

suite "Excel serial date":
  test "matches the reference simulation output":
    check at(0.25).serialDate == 45658.010416666664
    check at(167.75).serialDate == 45664.989583333336
    check at(8759.75).serialDate == 46022.989583333336

  test "accumulates or loops past the reference year":
    check at(8760.0).serialDate == 46023.0 # 2026-01-01
    check at(8760.0, smLoop).serialDate == 45658.0 # 2025-01-01

  test "skips February 29 in leap years":
    check at(58 * 24.0, smLoop, 2024).serialDate == 45350.0 # 2024-02-28
    check at(59 * 24.0, smLoop, 2024).serialDate == 45352.0 # 2024-03-01
    check at(59 * 24.0, smLoop, 2100).serialDate == 73110.0 # 2100-03-01, not a leap year

  test "absorbs float error like the calendar outputs":
    check at(59 * 24.0 - 1e-10, smLoop, 2024).serialDate == 45352.0 # Not February 29
    check at(8760.0 - 1e-10, smLoop, 2025).serialDate == 45658.0 # Loops, not 2026-01-01

suite "Datetime outputs":
  test "splits a time into calendar values":
    let o = at(13.5) # 2025-01-01 13:30, a Wednesday
    check o.serialDate == 45658.5625
    check o.unixTimestamp == 1735738200
    check o.year == 2025
    check o.quarterOfYear == 1
    check o.season == 1
    check o.monthOfYear == 1
    check o.weekOfYear == 1
    check o.dayOfYear == 1
    check o.decimalDayOfYear == 1.5625
    check o.dayOfMonth == 1
    check o.dayOfWeek == 3
    check o.daysInMonth == 31
    check o.isWeekend == 0
    check o.hourOfYear == 13.5
    check o.hourOfDay == 13
    check o.decimalHourOfDay == 13.5
    check o.minuteOfYear == 810
    check o.minuteOfDay == 810
    check o.minuteOfHour == 30
    check o.secondOfMinute == 0
    check o.hourOfSimulation == 13.5
    check o.dayOfSimulation == 1
    check o.monthOfSimulation == 1
    check o.yearOfSimulation == 1

  test "labels the instant, like the serial date":
    check at(24.0).dayOfMonth == 2
    check at(24.0).hourOfDay == 0

  test "absorbs float error":
    check at(12.9999999999).hourOfDay == 13
    check at(0.1 + 0.2).secondOfMinute == 0 # 00:18:00

  test "counts seconds":
    let o = at(13 + 754 / 3600) # 13:12:34
    check o.minuteOfHour == 12
    check o.secondOfMinute == 34

  test "weekends and month ends":
    check at(2 * 24.0 + 1).isWeekend == 0 # Friday 2025-01-03
    check at(3 * 24.0 + 1).isWeekend == 1 # Saturday
    check at(4 * 24.0 + 1).isWeekend == 1 # Sunday
    check at(5 * 24.0 + 1).isWeekend == 0 # Monday
    let o = at(364 * 24.0 + 12) # 2025-12-31
    check o.quarterOfYear == 4
    check o.monthOfYear == 12
    check o.dayOfMonth == 31
    check o.weekOfYear == 1 # ISO week 1 of 2026
    check at(58 * 24.0).daysInMonth == 28 # February

  test "ISO weeks around the new year":
    check at(1.0, year = 2022).weekOfYear == 52 # Saturday 2022-01-01 is in ISO week 52 of 2021
    check at(364 * 24.0 + 1, year = 2026).weekOfYear == 53 # Thursday 2026-12-31

  test "first and last day of every month":
    const firstDays = [1, 32, 60, 91, 121, 152, 182, 213, 244, 274, 305, 335]
    const lengths = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
    for i in 0..11:
      let
        first = at(float(firstDays[i] - 1) * 24.0)
        last = at(float(firstDays[i] + lengths[i] - 2) * 24.0)
      check first.monthOfYear == float(i + 1)
      check first.dayOfMonth == 1
      check last.monthOfYear == float(i + 1)
      check last.dayOfMonth == float(lengths[i])
      check last.daysInMonth == float(lengths[i])

  test "accumulates over years with real weekdays":
    let y2 = at(8760.0) # 2026-01-01, a Thursday
    check y2.year == 2026
    check y2.yearOfSimulation == 2
    check y2.dayOfYear == 1
    check y2.hourOfYear == 0
    check y2.dayOfWeek == 4
    check at(2 * 8760.0).weekOfYear == 53 # Friday 2027-01-01 is in ISO week 53 of 2026

  test "loops within the reference year":
    let o = at(8760.0, smLoop)
    check o.year == 2025
    check o.yearOfSimulation == 2
    check o.dayOfWeek == 3

  test "follows the TRNSYS calendar in leap years":
    let o = at(59 * 24.0, smLoop, 2024) # TRNSYS day 60 is March 1
    check o.dayOfYear == 60
    check o.monthOfYear == 3
    check o.dayOfMonth == 1
    check o.dayOfWeek == 4 # Weekdays never skip: Thursday, though the real 2024-03-01 is a Friday

  test "flags the first timestep inside a new period":
    check at(24.0).isNewDay == 0 # Still the last hour of January 1
    check at(25.0).isNewDay == 1
    check at(26.0).isNewDay == 0
    check at(1.0).isNewDay == 1 # The first timestep starts a day
    check at(24.25, step = 0.25).isNewDay == 1
    check at(24.5, step = 0.25).isNewDay == 0
    check at(5 * 24.0 + 1).isNewWeek == 1 # Monday 2025-01-06
    check at(4 * 24.0 + 1).isNewWeek == 0
    check at(8761.0).isNewWeek == 0 # Thursday 2026-01-01: same week as Wednesday
    check at(8761.0, smLoop).isNewWeek == 1 # The loop restarts weekdays
    check at(8762.0, smLoop).isNewWeek == 0
    check at(31 * 24.0 + 1).isNewMonth == 1 # February 1
    check at(31 * 24.0 + 2).isNewMonth == 0
    check at(8761.0).isNewYear == 1
    check at(8761.0, smLoop).isNewYear == 1
    check at(8760.0).isNewYear == 0

  test "counts from the simulation start":
    let may = at(2880.0 + 30.5, start = 2880.0) # Started on May 1
    check may.hourOfSimulation == 30.5
    check may.dayOfSimulation == 2
    check may.monthOfSimulation == 1
    let nextJanuary = at(8760.0 + 24, start = 2880.0)
    check nextJanuary.monthOfSimulation == 9
    check nextJanuary.yearOfSimulation == 2

  test "meteorological seasons":
    const firstDays = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334]
    const seasons = [1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4, 1]
    for month in 0..11:
      let season = at(float(firstDays[month]) * 24.0 + 12).season
      check season == float(seasons[month])
