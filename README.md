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

## Configuration

### Parameters

1. _`Mode`_ (`integer`, default: `1`)

   How multi-year simulations are handled:
   - `1`: time accumulates across years
   - `2`: time loops within the reference year

2. _`Reference Year`_ (`integer`, default: `2025`)

   Simulation starting year. It must be between `1901` and `3000`.

### Outputs

#### Timestamps

1. _`Excel Timestamp`_ (`real`)

   Excel serial datetime, in days.

2. _`Unix Timestamp`_ (`real`)

   Seconds since 1970-01-01, local time written as UTC.

#### Date

3. _`Year`_ (`integer`)

   Calendar year, e.g. `2025`. In Mode 2 it stays the reference year.

4. _`Quarter of Year`_ (`integer`)

   Quarter of the year, `1`–`4`.

5. _`Season`_ (`integer`)

   Meteorological season, Northern Hemisphere:
   - `1`: Winter (Dec–Feb)
   - `2`: Spring (Mar–May)
   - `3`: Summer (Jun–Aug)
   - `4`: Fall (Sep–Nov)

6. _`Month of Year`_ (`integer`)

   Month of the year, `1`–`12`.

7. _`Week of Year`_ (`integer`)

   ISO week of the year, `1`–`53`. Weeks start on Monday.

8. _`Day of Year`_ (`integer`)

   Day of the year, `1`–`365`.

9. _`Decimal Day of Year`_ (`real`)

   Day of the year with the fraction of the day, `1` to <`366`.

10. _`Day of Month`_ (`integer`)

    Day of the month, `1`–`31`.

11. _`Day of Week`_ (`integer`)

    Day of the week, `1`–`7`, Monday = `1`.

12. _`Days in Month`_ (`integer`)

    Number of days in the current month, `28`–`31`.

13. _`Is Weekend`_ (`integer`)

    `1` on Saturday and Sunday, else `0`.

#### Time

14. _`Hour of Year`_ (`real`)

    Hours since January 1 at 00:00, `0` to <`8760`, fractional.

15. _`Hour of Day`_ (`integer`)

    Hour of the day, `0`–`23`.

16. _`Decimal Hour of Day`_ (`real`)

    Hours since midnight, `0` to <`24`, fractional.

17. _`Minute of Year`_ (`real`)

    Minutes since January 1 at 00:00, `0` to <`525600`, fractional.

18. _`Minute of Day`_ (`integer`)

    Minute of the day, `0`–`1439`.

19. _`Minute of Hour`_ (`integer`)

    Minute of the hour, `0`–`59`.

20. _`Second of Minute`_ (`integer`)

    Second of the minute, `0`–`59`.

#### New period flags

21. _`Is New Day`_ (`integer`)

    `1` on the first timestep inside a new day, else `0`.

22. _`Is New Week`_ (`integer`)

    `1` on the first timestep inside a new week (Monday), or a new year in Mode 2, else `0`.

23. _`Is New Month`_ (`integer`)

    `1` on the first timestep inside a new month, else `0`.

24. _`Is New Year`_ (`integer`)

    `1` on the first timestep inside a new year, else `0`.

#### Simulation counters

25. _`Hour of Simulation`_ (`real`)

    Hours since the simulation start (`TIME - START`), fractional.

26. _`Day of Simulation`_ (`integer`)

    `1` on the start day, then `2`, `3`…

27. _`Month of Simulation`_ (`integer`)

    `1` in the start month, then `2`, `3`…

28. _`Year of Simulation`_ (`integer`)

    `1` in the start year, then `2`, `3`…

> [!NOTE]  
> TRNSYS years always have 8,760 hours, so February 29 is never simulated.
>
> - `Excel Timestamp` and `Unix Timestamp` follow the real calendar: in a leap year, they jump from February 28 to March 1.
> - The other outputs follow the TRNSYS calendar: every year has 365 days, and weekdays
>   never skip a day. They start from the real weekday of January 1 of the reference year,
>   so after February 28 of a leap year, `Day of Week` is one day behind the real calendar.
>
> To keep both in line, choose a non-leap reference year (in Mode 1, later years can still be leap years).

## Usage

### In TRNSYS

Connect `Excel Timestamp` to a printer such as Type 25, alongside your other outputs.
Connect the calendar outputs to any type that needs them, such as `Is Weekend` to a schedule.
See the [example deck](Examples/datetime.dck).

### In Excel

To display `Excel Timestamp` as a datetime in Excel, change the cell format. The value stays a number, so sorting, charts and calculations still work:

1. Select the `Excel Timestamp` column and press `Ctrl+1`.
2. Under **Number** > **Custom**, enter this in **Type**:

```text
yyyy-mm-dd hh:mm:ss
```

## License

datetime.trnsys is available under the [MIT License](LICENSE).
