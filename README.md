# The Portal's Hidden Tax

This is my entry for Purdue's Boiler Up, Hammer Data challenge (Love Data Week 2027).
I wanted to see if the transfer portal is pulling the best players away from mid-major
women's basketball programs, and how much that actually costs them in wins.

Dashboard: [(https://public.tableau.com/app/profile/carson.hamman/viz/ThePortalshiddenTax/ThePortalsHiddenTax)]
## Data
What's in here:
- raw/CPIAUCNS.csv is CPI from FRED, which I used to adjust spending for inflation
  (https://fred.stlouisfed.org/series/CPIAUCNS)

What's not in here:
- The NCAA women's basketball data set from the challenge. It's way too big for GitHub.
  It comes from ESPN through SportsDataverse's wehoop, and you can download it from the
  Big Ten Academic Alliance's Love Data Week page (https://btaa.org/technology/love-data-week).
  Put teams.csv, rankings.csv, games.csv, team_box.csv and game_box.csv in the raw folder.

- The spending data from the Dept. of Education's EADA site (https://ope.ed.gov/athletics/).
  GitHub wouldn't take the spreadsheets. Download the school-level data file for 2017–2020
  and 2022–2025, save each one in raw/eada as schools_YYYY.xlsx (like schools_2025.xlsx).

## How to run it
Set Stata's working directory to this folder and run code/00Master.do.
That rebuilds every CSV the dashboard uses into the output folder.

## What each file does
- 01–05 clean everything up and merge it together
- 08transfers.do runs the regression and makes the calculator numbers
- 09charts.do exports the data for each chart (labeled by dashboard section)
- 06 and 07 are exploratory stuff I tried but didn't end up using

## A few notes
- A transfer is just a player who's on a different team than the season before.
- Power conferences are the ACC, Big East, Big Ten, Big 12, Pac-12 and SEC. Everyone else is a mid-major.
- This shows associations, not proof that transfers cause the drop in wins.

Carson Hamman, Purdue University
