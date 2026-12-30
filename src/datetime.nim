## Conversion of TRNSYS simulation time to Excel serial dates and calendar values.

import std/math
from std/times import Month, getDayOfWeek, isLeapYear

type
  SerialMode* = enum
    smAccumulate = 1 ## Time accumulates over multiple years from the reference year.
    smLoop = 2 ## Time loops within the reference year.

  DatetimeOutputs* = object
    ## Type outputs, as TRNSYS reals.
    serialDate*, unixTimestamp*: float
    year*, quarterOfYear*, season*, monthOfYear*, weekOfYear*, dayOfYear*: float
    decimalDayOfYear*, dayOfMonth*, dayOfWeek*, daysInMonth*, isWeekend*: float
    hourOfYear*, hourOfDay*, decimalHourOfDay*, minuteOfYear*: float
    minuteOfDay*, minuteOfHour*, secondOfMinute*: float
    isNewDay*, isNewWeek*, isNewMonth*, isNewYear*: float
    hourOfSimulation*, dayOfSimulation*, monthOfSimulation*, yearOfSimulation*: float

  Calendar = object
    ## A TRNSYS-calendar instant. `month` is zero-based.
    yearIndex, day: int64 ## Years and days since TIME = 0.
    msOfYear, msOfDay: int64
    year, dayOfYear, month, dayOfMonth, dayOfWeek: int

const
  ExcelEpoch = 693593 ## Days from 0001-01-01 to 1899-12-30 (Gregorian).
  March1 = 60 ## Day of year in a non-leap year.
  DaysPerMonth = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
  MsPerMinute = 60_000'i64
  MsPerHour = 60 * MsPerMinute
  MsPerDay = 24 * MsPerHour
  MsPerYear = 365 * MsPerDay
  UnixEpoch = 25569.0 ## Excel serial date of 1970-01-01.

func toMs(time: float): int64 =
  ## Rounded to the millisecond so float error never turns 13:00 into 12:59:59.999.
  int64(round(time * float(MsPerHour)))

func calendar(ms: int64, mode: SerialMode, referenceYear: int): Calendar =
  ## TRNSYS calendar: 365-day years, and weekdays that never skip a day, starting from the
  ## real weekday of January 1 of the reference year. In Mode 2, weekdays restart with each
  ## looped year.
  result = Calendar(
    yearIndex: floorDiv(ms, MsPerYear),
    day: floorDiv(ms, MsPerDay),
    msOfYear: floorMod(ms, MsPerYear),
    msOfDay: floorMod(ms, MsPerDay))
  result.year =
    case mode
    of smAccumulate: referenceYear + int(result.yearIndex)
    of smLoop: referenceYear
  result.dayOfYear = int(result.msOfYear div MsPerDay) + 1
  let dayIndex =
    case mode
    of smAccumulate: result.day
    of smLoop: int64(result.dayOfYear - 1)
  result.dayOfWeek = int(floorMod(ord(getDayOfWeek(1, mJan, referenceYear)) + dayIndex, 7)) + 1
  result.dayOfMonth = result.dayOfYear
  while result.dayOfMonth > DaysPerMonth[result.month]:
    result.dayOfMonth -= DaysPerMonth[result.month]
    inc result.month

func serialDate(c: Calendar): float =
  ## TRNSYS years have no February 29, so it is skipped when the calendar year is a leap year.
  let
    priorYears = c.year - 1
    januaryFirst =
      365 * priorYears + priorYears div 4 - priorYears div 100 + priorYears div 400 - ExcelEpoch
    leapDay = ord(isLeapYear(c.year) and c.dayOfYear >= March1)
  float(januaryFirst + c.dayOfYear - 1 + leapDay) + float(c.msOfDay) / float(MsPerDay)

func datetimeOutputs*(time, startTime, timestep: float, mode: SerialMode,
    referenceYear: int): DatetimeOutputs =
  ## All type outputs at simulation `time` (hours). Apart from the serial date and Unix
  ## timestamp, they follow the TRNSYS calendar.
  let
    ms = toMs(time)
    startMs = toMs(startTime)
    now = calendar(ms, mode, referenceYear)
    start = calendar(startMs, mode, referenceYear)
    stepStart = calendar(toMs(time - timestep), mode, referenceYear)
    prevStart = calendar(toMs(time - 2 * timestep), mode, referenceYear)
    isNewDay = stepStart.day != prevStart.day
    isNewYear = stepStart.yearIndex != prevStart.yearIndex
    isNewWeek = (mode == smLoop and isNewYear) or (isNewDay and
      (stepStart.dayOfWeek == 1 or stepStart.dayOfWeek < prevStart.dayOfWeek))
    isNewMonth = isNewYear or stepStart.month != prevStart.month
    # ISO week: the week of the year holding this week's Thursday.
    thursday = now.dayOfYear - now.dayOfWeek + 4
    weekOfYear =
      if thursday < 1: (thursday + 364) div 7 + 1
      elif thursday > 365: 1
      else: (thursday - 1) div 7 + 1
    serialDate = now.serialDate

  result = DatetimeOutputs(
    serialDate: serialDate,
    unixTimestamp: round((serialDate - UnixEpoch) * float(MsPerDay)) / 1000.0,
    year: float(now.year),
    quarterOfYear: float(now.month div 3 + 1),
    season: float((now.month + 1) mod 12 div 3 + 1),
    monthOfYear: float(now.month + 1),
    weekOfYear: float(weekOfYear),
    dayOfYear: float(now.dayOfYear),
    decimalDayOfYear: 1.0 + float(now.msOfYear) / float(MsPerDay),
    dayOfMonth: float(now.dayOfMonth),
    dayOfWeek: float(now.dayOfWeek),
    daysInMonth: float(DaysPerMonth[now.month]),
    isWeekend: float(ord(now.dayOfWeek >= 6)),
    hourOfYear: float(now.msOfYear) / float(MsPerHour),
    hourOfDay: float(now.msOfDay div MsPerHour),
    decimalHourOfDay: float(now.msOfDay) / float(MsPerHour),
    minuteOfYear: float(now.msOfYear) / float(MsPerMinute),
    minuteOfDay: float(now.msOfDay div MsPerMinute),
    minuteOfHour: float(now.msOfDay div MsPerMinute mod 60),
    secondOfMinute: float(now.msOfDay div 1000 mod 60),
    isNewDay: float(ord(isNewDay)),
    isNewWeek: float(ord(isNewWeek)),
    isNewMonth: float(ord(isNewMonth)),
    isNewYear: float(ord(isNewYear)),
    hourOfSimulation: float(ms - startMs) / float(MsPerHour),
    dayOfSimulation: float(now.day - start.day + 1),
    monthOfSimulation:
      float((now.yearIndex - start.yearIndex) * 12 + now.month - start.month + 1),
    yearOfSimulation: float(now.yearIndex - start.yearIndex + 1))
