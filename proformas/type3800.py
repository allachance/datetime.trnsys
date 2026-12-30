"""Write the Type3800 proforma for TRNSYS 18: `uv run proformas/type3800.py Type3800.xmltmf`.

`nimble dist` runs it. Studio takes the icon from the Type3800.bmp beside the proforma.
"""

import sys
from typing import TypedDict

import trncode

DETAILS = """\
Type3800 converts TRNSYS simulation time into an Excel serial date, a Unix timestamp and calendar values \
(year, quarter, season, month, ISO week, day, hour, minute, second), with flags that mark each new day, week, \
month and year, and counters of elapsed simulation time.

Notes:
 - Outputs describe the instant at the end of the timestep: at TIME = 24, it is day 2 at 00:00. \
The "Is New" flags instead mark the first timestep inside the new period, when a daily, weekly, monthly or \
yearly total should reset.
 - TRNSYS years have 8,760 hours, so February 29 is never simulated. Excel Timestamp and Unix Timestamp follow \
the real calendar and jump from February 28 to March 1 in leap years. The other outputs use 365-day years and \
weekdays that never skip a day, starting from the real weekday of January 1 of the reference year.
 - To keep both calendars in line, choose a non-leap reference year."""

# Parameter definitions
MODE = (
    "(1): Time accumulates over multiple years from a reference year.\n"
    "(2): Time loops within the reference year."
)
REFERENCE_YEAR = "Starting year for the conversion (e.g., 2025).\n\nMust be between 1901 and 3000"

# Output definitions
EXCEL_TIMESTAMP = "Days since 1899-12-30 00:00, following the real calendar. In Excel, format the cell as a date to display it."
UNIX_TIMESTAMP = "Seconds since 1970-01-01 00:00, following the real calendar like Excel Timestamp. No time zone: the simulation's local time is written as if it were UTC."
YEAR = "Calendar year. In Mode 2 it stays the reference year."
QUARTER_OF_YEAR = "Quarter of the year (1-4)."
SEASON = "Meteorological season, Northern Hemisphere: 1 Winter (Dec-Feb), 2 Spring (Mar-May), 3 Summer (Jun-Aug), 4 Fall (Sep-Nov)."
MONTH_OF_YEAR = "Month of the year (1-12)."
WEEK_OF_YEAR = "ISO week of the year (1-53). Weeks start on Monday; early January can be in week 52 or 53 and late December in week 1."
DAY_OF_YEAR = "Day of the year (1-365)."
DECIMAL_DAY_OF_YEAR = "Day of the year with the fraction of the day (1 to <366)."
DAY_OF_MONTH = "Day of the month (1-31)."
DAY_OF_WEEK = "Day of the week (1-7, Monday = 1)."
DAYS_IN_MONTH = "Number of days in the current month (28-31)."
IS_WEEKEND = "1 on Saturday and Sunday, 0 otherwise."
HOUR_OF_YEAR = "Hours since January 1 at 00:00 (0 to <8760), fractional."
HOUR_OF_DAY = "Hour of the day (0-23)."
DECIMAL_HOUR_OF_DAY = "Hours since midnight (0 to <24), fractional."
MINUTE_OF_YEAR = "Minutes since January 1 at 00:00 (0 to <525600), fractional."
MINUTE_OF_DAY = "Minute of the day (0-1439)."
MINUTE_OF_HOUR = "Minute of the hour (0-59)."
SECOND_OF_MINUTE = "Second of the minute (0-59)."
IS_NEW_DAY = "1 on the first timestep inside a new day, 0 otherwise. With 1 h steps: TIME = 25, 49, ..."
IS_NEW_WEEK = "1 on the first timestep inside a new week (starting Monday), 0 otherwise."
IS_NEW_MONTH = "1 on the first timestep inside a new month, 0 otherwise."
IS_NEW_YEAR = "1 on the first timestep inside a new year, 0 otherwise."
HOUR_OF_SIMULATION = "Hours since the simulation start (TIME - START), fractional."
DAY_OF_SIMULATION = "Calendar day of the simulation: 1 on the start day, then 2, 3, ..."
MONTH_OF_SIMULATION = "Calendar month of the simulation: 1 in the start month, then 2, 3, ..."
YEAR_OF_SIMULATION = "Calendar year of the simulation: 1 in the start year, then 2, 3, ..."


class Unit(TypedDict):
    """Typed so that `**DIMENSIONLESS` only matches these three keywords of `add`."""

    dimension: str
    unit: str
    symbol: str


DIMENSIONLESS: Unit = {"dimension": "Dimensionless", "unit": "-", "symbol": "SN"}

datetime = trncode.Proforma(
    format_version="4.0",
    object="Datetime",
    type=3800,
    author="Alex Lachance",
    organization="Independent Developer",
    editor="NA",
    creation_date="May 01, 2025",
    modification_date="Dec 01, 2026",
    mode="conventional",
    validation=["qualitative", "in_assembly"],
    max_instance=9999,
    details=DETAILS,
)

datetime.add("parameter", "Mode", type="integer", min=1, max=2, default=1, definition=MODE, **DIMENSIONLESS)
datetime.add("parameter", "Reference Year", type="integer", min=1901, max=3000, default=2025, definition=REFERENCE_YEAR, **DIMENSIONLESS)

datetime.add("output", "Excel Timestamp", type="real", definition=EXCEL_TIMESTAMP, **DIMENSIONLESS)
datetime.add("output", "Unix Timestamp", type="real", definition=UNIX_TIMESTAMP, **DIMENSIONLESS)
datetime.add("output", "Year", type="integer", definition=YEAR, **DIMENSIONLESS)
datetime.add("output", "Quarter of Year", type="integer", definition=QUARTER_OF_YEAR, **DIMENSIONLESS)
datetime.add("output", "Season", type="integer", definition=SEASON, **DIMENSIONLESS)
datetime.add("output", "Month of Year", type="integer", definition=MONTH_OF_YEAR, **DIMENSIONLESS)
datetime.add("output", "Week of Year", type="integer", definition=WEEK_OF_YEAR, **DIMENSIONLESS)
datetime.add("output", "Day of Year", type="integer", definition=DAY_OF_YEAR, **DIMENSIONLESS)
datetime.add("output", "Decimal Day of Year", type="real", definition=DECIMAL_DAY_OF_YEAR, **DIMENSIONLESS)
datetime.add("output", "Day of Month", type="integer", definition=DAY_OF_MONTH, **DIMENSIONLESS)
datetime.add("output", "Day of Week", type="integer", definition=DAY_OF_WEEK, **DIMENSIONLESS)
datetime.add("output", "Days in Month", type="integer", definition=DAYS_IN_MONTH, **DIMENSIONLESS)
datetime.add("output", "Is Weekend", type="integer", definition=IS_WEEKEND, **DIMENSIONLESS)
datetime.add("output", "Hour of Year", type="real", definition=HOUR_OF_YEAR, **DIMENSIONLESS)
datetime.add("output", "Hour of Day", type="integer", definition=HOUR_OF_DAY, **DIMENSIONLESS)
datetime.add("output", "Decimal Hour of Day", type="real", definition=DECIMAL_HOUR_OF_DAY, **DIMENSIONLESS)
datetime.add("output", "Minute of Year", type="real", definition=MINUTE_OF_YEAR, **DIMENSIONLESS)
datetime.add("output", "Minute of Day", type="integer", definition=MINUTE_OF_DAY, **DIMENSIONLESS)
datetime.add("output", "Minute of Hour", type="integer", definition=MINUTE_OF_HOUR, **DIMENSIONLESS)
datetime.add("output", "Second of Minute", type="integer", definition=SECOND_OF_MINUTE, **DIMENSIONLESS)
datetime.add("output", "Is New Day", type="integer", definition=IS_NEW_DAY, **DIMENSIONLESS)
datetime.add("output", "Is New Week", type="integer", definition=IS_NEW_WEEK, **DIMENSIONLESS)
datetime.add("output", "Is New Month", type="integer", definition=IS_NEW_MONTH, **DIMENSIONLESS)
datetime.add("output", "Is New Year", type="integer", definition=IS_NEW_YEAR, **DIMENSIONLESS)
datetime.add("output", "Hour of Simulation", type="real", definition=HOUR_OF_SIMULATION, **DIMENSIONLESS)
datetime.add("output", "Day of Simulation", type="integer", definition=DAY_OF_SIMULATION, **DIMENSIONLESS)
datetime.add("output", "Month of Simulation", type="integer", definition=MONTH_OF_SIMULATION, **DIMENSIONLESS)
datetime.add("output", "Year of Simulation", type="integer", definition=YEAR_OF_SIMULATION, **DIMENSIONLESS)

print("wrote", datetime.to_xmltmf(sys.argv[1]))
