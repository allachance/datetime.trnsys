## Writes the Type3800 proforma for TRNSYS 18 with TRNCode; `nimble dist` runs it with the path to write.
##
## Studio takes the icon from the Type3800.bmp beside the proforma.

import std/os

import ../vendor/trncode

const
  Details =
    "Type3800 converts TRNSYS simulation time into an Excel serial date, a Unix timestamp and " &
    "calendar values (year, quarter, season, month, ISO week, day, hour, minute, second), with flags " &
    "that mark each new day, week, month and year, and counters of elapsed simulation time.\n" &
    "\n" &
    "Notes:\n" &
    " - Outputs describe the instant at the end of the timestep: at TIME = 24, it is day 2 at 00:00. " &
    "The \"Is New\" flags instead mark the first timestep inside the new period, when a daily, weekly, " &
    "monthly or yearly total should reset.\n" &
    " - TRNSYS years have 8,760 hours, so February 29 is never simulated. Excel Timestamp and Unix " &
    "Timestamp follow the real calendar and jump from February 28 to March 1 in leap years. The " &
    "other outputs use 365-day years and weekdays that never skip a day, starting from the real " &
    "weekday of January 1 of the reference year.\n" &
    " - To keep both calendars in line, choose a non-leap reference year."

let datetime = newProforma(
  name = "Datetime",
  typeNumber = 3800,
  author = "Alex Lachance",
  organization = "Independent Developer",
  editor = "NA",
  creationDate = "May 01, 2025",
  modificationDate = "Dec 01, 2026",
  mode = "conventional",
  validation = @["qualitative", "in_assembly"],
  maxInstance = 9999,
  details = Details)

# Parameter definitions
const
  Mode =
    "(1): Time accumulates over multiple years from a reference year.\n" &
    "(2): Time loops within the reference year."
  ReferenceYear = "Starting year for the conversion (e.g., 2025).\n\nMust be between 1901 and 3000"

# Output definitions
const
  ExcelTimestamp = "Days since 1899-12-30 00:00, following the real calendar. In Excel, format the cell as a date to display it."
  UnixTimestamp = "Seconds since 1970-01-01 00:00, following the real calendar like Excel Timestamp. No time zone: the simulation's local time is written as if it were UTC."
  Year = "Calendar year. In Mode 2 it stays the reference year."
  QuarterOfYear = "Quarter of the year (1-4)."
  Season = "Meteorological season, Northern Hemisphere: 1 Winter (Dec-Feb), 2 Spring (Mar-May), 3 Summer (Jun-Aug), 4 Fall (Sep-Nov)."
  MonthOfYear = "Month of the year (1-12)."
  WeekOfYear = "ISO week of the year (1-53). Weeks start on Monday; early January can be in week 52 or 53 and late December in week 1."
  DayOfYear = "Day of the year (1-365)."
  DecimalDayOfYear = "Day of the year with the fraction of the day (1 to <366)."
  DayOfMonth = "Day of the month (1-31)."
  DayOfWeek = "Day of the week (1-7, Monday = 1)."
  DaysInMonth = "Number of days in the current month (28-31)."
  IsWeekend = "1 on Saturday and Sunday, 0 otherwise."
  HourOfYear = "Hours since January 1 at 00:00 (0 to <8760), fractional."
  HourOfDay = "Hour of the day (0-23)."
  DecimalHourOfDay = "Hours since midnight (0 to <24), fractional."
  MinuteOfYear = "Minutes since January 1 at 00:00 (0 to <525600), fractional."
  MinuteOfDay = "Minute of the day (0-1439)."
  MinuteOfHour = "Minute of the hour (0-59)."
  SecondOfMinute = "Second of the minute (0-59)."
  IsNewDay = "1 on the first timestep inside a new day, 0 otherwise. With 1 h steps: TIME = 25, 49, ..."
  IsNewWeek = "1 on the first timestep inside a new week (starting Monday), 0 otherwise."
  IsNewMonth = "1 on the first timestep inside a new month, 0 otherwise."
  IsNewYear = "1 on the first timestep inside a new year, 0 otherwise."
  HourOfSimulation = "Hours since the simulation start (TIME - START), fractional."
  DayOfSimulation = "Calendar day of the simulation: 1 on the start day, then 2, 3, ..."
  MonthOfSimulation = "Calendar month of the simulation: 1 in the start month, then 2, 3, ..."
  YearOfSimulation = "Calendar year of the simulation: 1 in the start year, then 2, 3, ..."

datetime.add("parameter", "Mode", valueType = "integer", min = 1, max = 2, default = 1, definition = Mode)
datetime.add("parameter", "Reference Year", valueType = "integer", min = 1901, max = 3000, default = 2025, definition = ReferenceYear)

datetime.add("output", "Excel Timestamp", valueType = "real", definition = ExcelTimestamp)
datetime.add("output", "Unix Timestamp", valueType = "real", definition = UnixTimestamp)
datetime.add("output", "Year", valueType = "integer", definition = Year)
datetime.add("output", "Quarter of Year", valueType = "integer", definition = QuarterOfYear)
datetime.add("output", "Season", valueType = "integer", definition = Season)
datetime.add("output", "Month of Year", valueType = "integer", definition = MonthOfYear)
datetime.add("output", "Week of Year", valueType = "integer", definition = WeekOfYear)
datetime.add("output", "Day of Year", valueType = "integer", definition = DayOfYear)
datetime.add("output", "Decimal Day of Year", valueType = "real", definition = DecimalDayOfYear)
datetime.add("output", "Day of Month", valueType = "integer", definition = DayOfMonth)
datetime.add("output", "Day of Week", valueType = "integer", definition = DayOfWeek)
datetime.add("output", "Days in Month", valueType = "integer", definition = DaysInMonth)
datetime.add("output", "Is Weekend", valueType = "integer", definition = IsWeekend)
datetime.add("output", "Hour of Year", valueType = "real", definition = HourOfYear)
datetime.add("output", "Hour of Day", valueType = "integer", definition = HourOfDay)
datetime.add("output", "Decimal Hour of Day", valueType = "real", definition = DecimalHourOfDay)
datetime.add("output", "Minute of Year", valueType = "real", definition = MinuteOfYear)
datetime.add("output", "Minute of Day", valueType = "integer", definition = MinuteOfDay)
datetime.add("output", "Minute of Hour", valueType = "integer", definition = MinuteOfHour)
datetime.add("output", "Second of Minute", valueType = "integer", definition = SecondOfMinute)
datetime.add("output", "Is New Day", valueType = "integer", definition = IsNewDay)
datetime.add("output", "Is New Week", valueType = "integer", definition = IsNewWeek)
datetime.add("output", "Is New Month", valueType = "integer", definition = IsNewMonth)
datetime.add("output", "Is New Year", valueType = "integer", definition = IsNewYear)
datetime.add("output", "Hour of Simulation", valueType = "real", definition = HourOfSimulation)
datetime.add("output", "Day of Simulation", valueType = "integer", definition = DayOfSimulation)
datetime.add("output", "Month of Simulation", valueType = "integer", definition = MonthOfSimulation)
datetime.add("output", "Year of Simulation", valueType = "integer", definition = YearOfSimulation)

echo "wrote ", datetime.toXmltmf(paramStr(1))
