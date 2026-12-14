# datetime.trnsys

TRNSYS component (Type3800) that converts simulation time into an Excel serial datetime and calendar values: year, month, week, day, hour, minute and second.

## Purpose

Type3800 bridges TRNSYS simulation outputs with spreadsheet tools such as Microsoft Excel by converting TRNSYS simulation time into Excel’s serial datetime format. This makes it easier to analyze, graph, and post-process TRNSYS results directly in Excel.

It also outputs calendar values such as the hour of the day or the day of the week, to drive schedules or group results inside TRNSYS.

## Requirements

- TRNSYS 17 or 18


## Installation

### With trn

Install with [trn](https://github.com/allachance/trn):

```powershell
trn install https://github.com/allachance/datetime.trnsys
```

It installs as `datetime`. To update it later:

```powershell
trn update datetime
```

### Manually

1. Download the relevant `.trnpkg` file from
   [GitHub Releases](https://github.com/allachance/datetime.trnsys/releases).
2. Change its extension to `.zip` and extract it.
3. Copy the `Studio` and `UserLib` folders into your TRNSYS directory

### After installing

Restart TRNSYS Studio, then find the component under:

**Utility (Addons) > Datetime**.

## Configuration

### Parameters

- _`Mode`_ (`integer`, default: `1`)

  How multi-year simulations are handled:
  - `1`: time accumulates across years
  - `2`: time loops within the reference year

- _`Reference Year`_ (`integer`, default: `2025`)

  Simulation starting year. It must be between `1901` and `3000`.

### Outputs

| # | Output | Range |
|---|---|---|
| 1 | Serial Date | Excel serial datetime, in days |
| 2 | Unix Timestamp | Seconds since 1970-01-01, local time written as UTC |
| 3 | Year | e.g. `2025`; stays the reference year in Mode 2 |
| 4 | Quarter of Year | `1`–`4` |
| 5 | Season | `1` Winter (Dec–Feb), `2` Spring, `3` Summer, `4` Fall (Sep–Nov); Northern Hemisphere |
| 6 | Month of Year | `1`–`12` |
| 7 | Week of Year | `1`–`53`, ISO weeks starting on Monday |
| 8 | Day of Year | `1`–`365` |
| 9 | Decimal Day of Year | `1` to <`366`, fractional |
| 10 | Day of Month | `1`–`31` |
| 11 | Day of Week | `1`–`7`, Monday = `1` |
| 12 | Days in Month | `28`–`31` |
| 13 | Is Weekend | `1` on Saturday and Sunday, else `0` |
| 14 | Hour of Year | `0` to <`8760`, fractional |
| 15 | Hour of Day | `0`–`23` |
| 16 | Decimal Hour of Day | `0` to <`24`, fractional |
| 17 | Minute of Year | `0` to <`525600`, fractional |
| 18 | Minute of Day | `0`–`1439` |
| 19 | Minute of Hour | `0`–`59` |
| 20 | Second of Minute | `0`–`59` |
| 21 | Is New Day | `1` on the first timestep inside a new day, else `0` |
| 22 | Is New Week | `1` on the first timestep inside a new week (Monday), or a new year in Mode 2, else `0` |
| 23 | Is New Month | `1` on the first timestep inside a new month, else `0` |
| 24 | Is New Year | `1` on the first timestep inside a new year, else `0` |
| 25 | Hour of Simulation | Hours since the simulation start (`TIME - START`), fractional |
| 26 | Day of Simulation | `1` on the start day, then `2`, `3`… |
| 27 | Month of Simulation | `1` in the start month, then `2`, `3`… |
| 28 | Year of Simulation | `1` in the start year, then `2`, `3`… |

Outputs describe the instant at the end of the timestep, like the serial date:
at `TIME = 24`, it is day 2 at 00:00.
The "Is New" flags are the exception: they mark the first timestep that runs inside
the new period, which is when a daily, weekly, monthly or yearly total should reset.
With 1 h steps, `Is New Day` is `1` at `TIME = 25, 49, …`.

As in Excel, ISO week numbers cross year ends: early January can be in week 52 or 53,
and late December in week 1.

> [!NOTE]  
> TRNSYS years always have 8,760 hours, so February 29 is never simulated.
>
> - `Serial Date` and `Unix Timestamp` follow the real calendar: in a leap year, they jump from February 28 to March 1.
> - The other outputs follow the TRNSYS calendar: every year has 365 days, and weekdays
>   never skip a day. They start from the real weekday of January 1 of the reference year,
>   so after February 28 of a leap year, `Day of Week` is one day behind the real calendar.
>
> To keep both in line, choose a non-leap reference year (in Mode 1, later years can still be leap years).

## Usage

### In TRNSYS

Connect `Serial Date` to a printer such as Type 25, alongside your other outputs.
Connect the calendar outputs to any type that needs them, such as `Is Weekend` to a schedule.
See the [example deck](Examples/serial-datetime.dck).

### In Excel

To display `Serial Date` as a datetime in Excel, change the cell format. The value stays a number, so sorting, charts and calculations still work:

1. Select the `Serial Date` column and press `Ctrl+1`.
2. Under **Number** > **Custom**, enter this in **Type**:

```text
yyyy-mm-dd hh:mm:ss
```
