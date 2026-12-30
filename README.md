# datetime.trnsys

TRNSYS component (Type3800) that converts simulation time into an Excel serial datetime, a Unix timestamp and calendar values such as the month, ISO week, day of the week and hour of the day.

Use the Excel datetime to analyze and graph TRNSYS results in a spreadsheet, and the calendar values to drive schedules or group results inside TRNSYS.

## Requirements

- TRNSYS 18 (64-bit)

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

1. Download the `.trnpkg` file from
   [GitHub Releases](https://github.com/allachance/datetime.trnsys/releases).
2. Change its extension to `.zip` and extract it.
3. Copy the `Studio` and `UserLib` folders into your TRNSYS directory.

### After installing

Restart TRNSYS Studio, then find the component under:

**Utility (Addons) > Datetime**.

## Usage

### In TRNSYS

Connect `Excel Timestamp` to a printer such as Type 25, alongside your other outputs.
Connect the calendar outputs to any type that needs them, such as `Is Weekend` to a schedule.
See the [example deck](examples/datetime.dck).

For example, with a reference year of 2025, the outputs at `TIME = 13.5` include:

- `Excel Timestamp`: `45658.5625`, which Excel displays as `2025-01-01 13:30:00`
- `Day of Week`: `3` (Wednesday)
- `Hour of Day`: `13`
- `Minute of Hour`: `30`

### In Excel

To display `Excel Timestamp` as a datetime in Excel, change the cell format. The value stays a number, so sorting, charts and calculations still work:

1. Select the `Excel Timestamp` column and press `Ctrl+1`.
2. Under **Number** > **Custom**, enter this in **Type**:

```text
yyyy-mm-dd hh:mm:ss
```

## Configuration

### Parameters

| # | Parameter | Type | Default | Description |
|--:|---|---|---|---|
| 1 | `Mode` | integer | `1` | How multi-year simulations are handled:<br>`1`: time accumulates across years<br>`2`: time loops within the reference year |
| 2 | `Reference Year` | integer | `2025` | Simulation starting year, from `1901` to `3000` |

### Outputs

#### Timestamps

| # | Output | Type | Description |
|--:|---|---|---|
| 1 | `Excel Timestamp` | real | Excel serial datetime, in days |
| 2 | `Unix Timestamp` | real | Seconds since 1970-01-01 00:00. It has no time zone: the simulation's local time is written as if it were UTC |

#### Date

| # | Output | Type | Description |
|--:|---|---|---|
| 3 | `Year` | integer | Calendar year, e.g. `2025`. In Mode 2 it stays the reference year |
| 4 | `Quarter of Year` | integer | `1`–`4` |
| 5 | `Season` | integer | Meteorological season, Northern Hemisphere:<br>`1`: Winter (Dec–Feb)<br>`2`: Spring (Mar–May)<br>`3`: Summer (Jun–Aug)<br>`4`: Fall (Sep–Nov) |
| 6 | `Month of Year` | integer | `1`–`12` |
| 7 | `Week of Year` | integer | ISO week, `1`–`53`, starting on Monday. Early January can be in week `52` or `53`, and late December in week `1` |
| 8 | `Day of Year` | integer | `1`–`365` |
| 9 | `Decimal Day of Year` | real | Day of the year with the fraction of the day, `1` to <`366` |
| 10 | `Day of Month` | integer | `1`–`31` |
| 11 | `Day of Week` | integer | `1`–`7`, Monday = `1` |
| 12 | `Days in Month` | integer | Number of days in the current month, `28`–`31` |
| 13 | `Is Weekend` | integer | `1` on Saturday and Sunday, else `0` |

#### Time

| # | Output | Type | Description |
|--:|---|---|---|
| 14 | `Hour of Year` | real | Hours since January 1 at 00:00, `0` to <`8760`, fractional |
| 15 | `Hour of Day` | integer | `0`–`23` |
| 16 | `Decimal Hour of Day` | real | Hours since midnight, `0` to <`24`, fractional |
| 17 | `Minute of Year` | real | Minutes since January 1 at 00:00, `0` to <`525600`, fractional |
| 18 | `Minute of Day` | integer | `0`–`1439` |
| 19 | `Minute of Hour` | integer | `0`–`59` |
| 20 | `Second of Minute` | integer | `0`–`59` |

#### New period flags

| # | Output | Type | Description |
|--:|---|---|---|
| 21 | `Is New Day` | integer | `1` on the first timestep inside a new day, else `0` |
| 22 | `Is New Week` | integer | `1` on the first timestep inside a new week (Monday), or a new year in Mode 2, else `0` |
| 23 | `Is New Month` | integer | `1` on the first timestep inside a new month, else `0` |
| 24 | `Is New Year` | integer | `1` on the first timestep inside a new year, else `0` |

#### Simulation counters

| # | Output | Type | Description |
|--:|---|---|---|
| 25 | `Hour of Simulation` | real | Hours since the simulation start (`TIME - START`), fractional |
| 26 | `Day of Simulation` | integer | `1` on the start day, then `2`, `3`… |
| 27 | `Month of Simulation` | integer | `1` in the start month, then `2`, `3`… |
| 28 | `Year of Simulation` | integer | `1` in the start year, then `2`, `3`… |

## Leap years

TRNSYS years always have 8,760 hours, so February 29 is never simulated. The outputs handle this in two ways:

- `Excel Timestamp` and `Unix Timestamp` follow the real calendar: in a leap year, they jump from February 28 to March 1.
- The other outputs follow the TRNSYS calendar: every year has 365 days, and weekdays never skip a day. They start from the real weekday of January 1 of the reference year.

After February 28 of a leap year, `Day of Week` is therefore one day behind the real calendar, which also shifts `Is Weekend`, `Is New Week` and `Week of Year`:

- In Mode 1, the shift carries over to the following years and grows by one day with each leap year.
- In Mode 2, weekdays restart on January 1 of each loop, so the shift never exceeds one day.

To keep both calendars in line, choose a non-leap reference year. In Mode 1, they then stay in line until February 28 of the next leap year.

## License

datetime.trnsys is available under the [MIT License](LICENSE).
