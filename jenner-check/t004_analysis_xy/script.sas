*******************************************************************************;
**************** 80-character banner for column width reference ***************;
* (set window width to banner width to calibrate line length to 80 characters *;
*******************************************************************************;

* jenner-check adaptation note.
This bundle adapts STAT6250-01_w18-team-9_project1_data_analysis_by_XY.sas
from stat6250-w18/team-9_project1. The original starts with a %include of the
teams data-preparation file, which defines the Median_Household_2015_Income_bins
and Unemployment_2015_rate_bins PROC FORMAT ranges used by the cross-tab at
the end of this file, and builds unemployment_analytic_file from
Unemployment.xls pulled over the wire. This bundle inlines the same PROC
FORMAT definitions plus a small fabricated data sample with the same column
shape in place of the %include, then runs the original PROC MEANS / PROC
PRINT / PROC FREQ research-question logic, titles, and footnotes unmodified;

* [jenner-check] format bins copied from the team's data-preparation file so
  the cross-tabulated PROC FREQ below can apply them;
proc format;
    value Median_Household_2015_Income_bins
        low-40572="Q1 Income"
        40572-48724.97="Q2 Income"
        48724.97-54337="Q3 Income"
        54337-high="Q4 Income"
    ;
    value Unemployment_2015_rate_bins
        low-<4.2="Q1 UR "
        4.2-<5.74="Q2 UR "
        5.74-<6.6="Q3 UR"
        6.6-high="Q4 UR"
    ;
run;

* [jenner-check] inline sample standing in for the %include of
  STAT6250-01_w18-team-9_project1_data_preparation.sas -- values are
  fabricated for testing, not the real ERS figures;
data unemployment_analytic_file;
    length State $2 Area_name $40;
    infile datalines dlm='|';
    input FIPS_Code $ State $ Area_name $
          Median_Household_2015_Income Unemployment_2015_rate;
    datalines;
01001|AL|Autauga County, AL|55317|4.1
01003|AL|Baldwin County, AL|52735|4.2
01005|AL|Barbour County, AL|32964|7.1
04013|AZ|Maricopa County, AZ|56731|4.3
06037|CA|Los Angeles County, CA|61015|6.0
06073|CA|San Diego County, CA|66529|4.6
12086|FL|Miami-Dade County, FL|46338|5.8
17031|IL|Cook County, IL|58234|5.4
36061|NY|New York County, NY|82459|3.3
48201|TX|Harris County, TX|55910|5.0
53033|WA|King County, WA|78123|3.0
08031|CO|Denver County, CO|53637|3.8
19153|IA|Polk County, IA|58982|3.7
40109|OK|Oklahoma County, OK|46012|4.0
55079|WI|Milwaukee County, WI|44988|5.7
;
run;


title1
'Research Question1: What is the mean value for unempolyment and median household income in the US in 2015?'
;

title2
'Rationale: This should help provide basic information on unemployment and household income status.'
;

footnote1
'Based on the above output, the average value for unemployment in the U.S. in 2015 is 5.74, meaning 5.74% of the total labor force is not being employed.'
;

footnote2
'Moreover, we can see that the average median household income in the U.S. in 2015 is 48724.97 dollars.'
;

footnote3
'The income and emplpoyment statistics will be an indicator for the following data analysis steps, it is meaningful to look at into states statistics.'
;

*
Methodology: Use PROC MEANS to get the descpriptive statistics of all the
observations from the temporary dataset created in the corresponding data-prep
file, including Q1, Q3, Mean, Min and Max.

Limitations: This methodology does not account for districts with missing data,
such as Purto Rico area, and there is a huge gap between areas in the US,
so the average lack of some credibility as an indicator.

Possible Follow-up Steps: Carefully review the variables for house median
income and unemployment rate, clean up the missing data and maybe use an
average rate as a proxy for increasing the accuracy.
;

proc means
        min q1 mean q3 max
        data=unemployment_analytic_file
    ;
    var
        Median_Household_2015_Income Unemployment_2015_rate
    ;
run;

title;
footnote;


title1
'Research Question2: What are the top 10 states with the highest median household income in 2015, and also what are their unemployment rate?'
;

title2
'Rationale: This should compare the states of economic well being and unemployment status .'
;

footnote1
'Based on the output, DC has the highest median household income, which is almost 1.5 times of national average rate.'
;

footnote2
'When we compare the unemployment rate states with top ten highest state median household income, we found DC, NJ and AK has much higher unemployment than national average.'
;

footnote3
'Surprisingly, AK is the only state with both high unemployment rate(1.63 times national average) and high median household income(1.25 times of national average).'
;

*
Methodology: Use PROC PRINT to print just the first 10 observations from
the temporary dataset created in the corresponding data-prep file.

Limitations: The missing data is not well treated, such as counties in AK.
Those will underestimate/overestimate the average statewide rate.

Follow-up Steps: A possible follow-up to this approach could use the
national average rate as a proxy to replace the missing data.
;

proc sort
        data=unemployment_analytic_file
        out=unemployment_analytic_file_temp
    ;
    by
        descending Median_Household_2015_Income
    ;
run;

proc print
        noobs
        data=unemployment_analytic_file_temp(obs=10)
    ;
    id
        State
    ;
    var
        Median_Household_2015_Income Unemployment_2015_rate
    ;
run;
title;
footnote;

title1
'Research Question3: Can "Unemployment Rate" be used to predict "Median household income"?'
;

title2
'Rationale: This would help determine whether outreach based upon high unemployment rate should be provided to increase household income. E.g., if unemployment is highly correlated with median household income, then areas with lower unemployment rate tend to have higher median household income.'
;

footnote1
"Based on the above output, there's no clear inferential pattern for predictingthe unemployment rate from the median household income since cell counts don't tend to follow trends for increasing or decreasing consistently."
;

footnote2
'However, this is an incredibly course analysis since only quartiles are used, so a follow-up analysis using a more sensitive instrument (like beta regression) might find useful correlations.'
;
*
Methodology: Use Proc means to get q1, q3, mean stats of each variable, create
formats to bin values of Median_Household_2015_Income and Unemployment_2015_rate
based upon their spread, and use proc freq to cross-tabulate bins.

Limitations: Even though predictive modeling is specified in the research
questions, this methodology solely relies on a crude descriptive technique
by looking at correlations along quartile values, which could be too coarse a
method to find actual association between the variables.

Follow-up Steps: A possible follow-up to this approach could use an inferential
statistical technique like beta regression, or use linear regression models
to find the relationship.
;

proc freq
    data=unemployment_analytic_file
    ;
    table
        Median_Household_2015_Income*Unemployment_2015_rate
        / missing norow nocol nopercent
    ;
	format
         Median_Household_2015_Income Median_Household_2015_Income_bins.
         Unemployment_2015_rate Unemployment_2015_rate_bins.
    ;
run;
title;
footnote;
