## Conversion of TRNSYS simulation time to Excel serial dates and calendar values.

import std/math
from std/times import Month, getDayOfWeek, isLeapYear

type
  SerialMode* = enum
    smAccumulate = 1 ## Time accumulates over multiple years from the reference year.
    smLoop = 2 ## Time loops within the reference year.

  DatetimeOutput* = enum
    ## Type outputs, in TRNSYS output order. Never reorder: decks link outputs by number.
    dtSerialDate, dtUnixTimestamp, dtYear, dtQuarterOfYear, dtSeason, dtMonthOfYear, dtWeekOfYear,
    dtDayOfYear, dtDecimalDayOfYear, dtDayOfMonth, dtDayOfWeek, dtDaysInMonth, dtIsWeekend,
    dtHourOfYear, dtHourOfDay, dtDecimalHourOfDay, dtMinuteOfYear, dtMinuteOfDay,
    dtMinuteOfHour, dtSecondOfMinute, dtIsNewDay, dtIsNewWeek, dtIsNewMonth, dtIsNewYear,
    dtHourOfSimulation, dtDayOfSimulation, dtMonthOfSimulation, dtYearOfSimulation

  Calendar = object
    ## A TRNSYS-calendar instant. `month` is zero-based.
    yearIndex, day: int64 ## Years and days since TIME = 0.
    msOfYear, msOfDay: int64
    dayOfYear, month, dayOfMonth, dayOfWeek: int

const
  HoursPerYear = 8760.0
  ExcelEpoch = 693593 ## Days from 0001-01-01 to 1899-12-30 (Gregorian).
  March1 = 59 ## Zero-based day of a non-leap year.
  DaysPerMonth = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
  MsPerMinute = 60_000'i64
  MsPerHour = 60 * MsPerMinute
  MsPerDay = 24 * MsPerHour
  MsPerYear = 365 * MsPerDay
  UnixEpoch = 25569.0 ## Excel serial date of 1970-01-01.

func excelSerialDatetime*(time: float, mode: SerialMode, referenceYear: int): float =
  ## Excel serial datetime of simulation `time` (hours). TRNSYS years have no
  ## February 29, so it is skipped when the calendar year is a leap year.
  let
    year =
      case mode
      of smAccumulate: referenceYear + int(time / HoursPerYear)
      of smLoop: referenceYear
    priorYears = year - 1
    januaryFirst =
      365 * priorYears + priorYears div 4 - priorYears div 100 + priorYears div 400 - ExcelEpoch
    hourOfYear = time mod HoursPerYear
    dayOfYear = int(hourOfYear / 24.0)
    leapDay = ord(isLeapYear(year) and dayOfYear >= March1)

  result = float(januaryFirst + dayOfYear + leapDay) + (hourOfYear mod 24.0) / 24.0

func toMs(time: float): int64 =
  ## Rounded to the millisecond so float error never turns 13:00 into 12:59:59.999.
  int64(round(time * float(MsPerHour)))

func calendar(ms: int64, mode: SerialMode, january1Weekday: int): Calendar =
  ## TRNSYS calendar: 365-day years, and weekdays that never skip a day.
  ## In Mode 2, weekdays restart with each looped year.
  result = Calendar(
    yearIndex: floorDiv(ms, MsPerYear),
    day: floorDiv(ms, MsPerDay),
    msOfYear: floorMod(ms, MsPerYear),
    msOfDay: floorMod(ms, MsPerDay))
  result.dayOfYear = int(result.msOfYear div MsPerDay) + 1
  let dayIndex =
    case mode
    of smAccumulate: result.day
    of smLoop: int64(result.dayOfYear - 1)
  result.dayOfWeek = int(floorMod(january1Weekday + dayIndex, 7)) + 1
  result.dayOfMonth = result.dayOfYear
  while result.dayOfMonth > DaysPerMonth[result.month]:
    result.dayOfMonth -= DaysPerMonth[result.month]
    inc result.month

func datetimeOutputs*(time, startTime, timestep: float, mode: SerialMode,
    referenceYear: int): array[DatetimeOutput, float] =
  ## All type outputs at simulation `time` (hours). Apart from the serial date and Unix
  ## timestamp, they follow the TRNSYS calendar, starting from the real weekday of
  ## January 1 of the reference year.
  let
    january1Weekday = ord(getDayOfWeek(1, mJan, referenceYear))
    ms = toMs(time)
    now = calendar(ms, mode, january1Weekday)
    start = calendar(toMs(startTime), mode, january1Weekday)
    # "Is New" flags are 1 on the first timestep inside a new period: compare where
    # this timestep and the previous one begin.
    stepStart = calendar(toMs(time - timestep), mode, january1Weekday)
    prevStart = calendar(toMs(time - 2 * timestep), mode, january1Weekday)
    isNewDay = stepStart.day != prevStart.day
    # shortcut: misses a Monday skipped over by timesteps of 7+ days, upgrade if anyone uses those.
    isNewWeek = isNewDay and
      (stepStart.dayOfWeek == 1 or stepStart.dayOfWeek < prevStart.dayOfWeek)
    isNewYear = stepStart.yearIndex != prevStart.yearIndex
    isNewMonth = isNewYear or stepStart.month != prevStart.month
    # ISO week: the week of the year holding this week's Thursday.
    thursday = now.dayOfYear - now.dayOfWeek + 4
    weekOfYear =
      if thursday < 1: (thursday + 364) div 7 + 1
      elif thursday > 365: 1
      else: (thursday - 1) div 7 + 1
    serialDate = excelSerialDatetime(time, mode, referenceYear)

  result = [
    dtSerialDate: serialDate,
    dtUnixTimestamp: round((serialDate - UnixEpoch) * 86_400_000.0) / 1000.0,
    dtYear: float(if mode == smAccumulate: referenceYear + int(now.yearIndex) else: referenceYear),
    dtQuarterOfYear: float(now.month div 3 + 1),
    # Meteorological seasons (Northern Hemisphere): 1 Winter (Dec-Feb), 2 Spring, 3 Summer, 4 Fall.
    dtSeason: float((now.month + 1) mod 12 div 3 + 1),
    dtMonthOfYear: float(now.month + 1),
    dtWeekOfYear: float(weekOfYear),
    dtDayOfYear: float(now.dayOfYear),
    dtDecimalDayOfYear: 1.0 + float(now.msOfYear) / float(MsPerDay),
    dtDayOfMonth: float(now.dayOfMonth),
    dtDayOfWeek: float(now.dayOfWeek),
    dtDaysInMonth: float(DaysPerMonth[now.month]),
    dtIsWeekend: float(ord(now.dayOfWeek >= 6)),
    dtHourOfYear: float(now.msOfYear) / float(MsPerHour),
    dtHourOfDay: float(now.msOfDay div MsPerHour),
    dtDecimalHourOfDay: float(now.msOfDay) / float(MsPerHour),
    dtMinuteOfYear: float(now.msOfYear) / float(MsPerMinute),
    dtMinuteOfDay: float(now.msOfDay div MsPerMinute),
    dtMinuteOfHour: float(now.msOfDay div MsPerMinute mod 60),
    dtSecondOfMinute: float(now.msOfDay div 1000 mod 60),
    dtIsNewDay: float(ord(isNewDay)),
    dtIsNewWeek: float(ord(isNewWeek)),
    dtIsNewMonth: float(ord(isNewMonth)),
    dtIsNewYear: float(ord(isNewYear)),
    dtHourOfSimulation: float(ms - toMs(startTime)) / float(MsPerHour),
    dtDayOfSimulation: float(now.day - start.day + 1),
    dtMonthOfSimulation: float((now.yearIndex - start.yearIndex) * 12 + now.month - start.month + 1),
    dtYearOfSimulation: float(now.yearIndex - start.yearIndex + 1)]
