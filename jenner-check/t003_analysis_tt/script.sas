*******************************************************************************;
**************** 80-character banner for column width reference ***************;
* (set window width to banner width to calibrate line length to 80 characters *;
*******************************************************************************;

* jenner-check adaptation note.
This bundle adapts STAT6250-01_w18-team-9_project1_data_analysis_by_TT.sas
from stat6250-w18/team-9_project1. The original starts with a %include of the
teams data-preparation file (which itself pulls Unemployment.xls over the
wire) to build unemployment_analytic_file, then runs the PROC MEANS, PROC
PRINT, and PROC FREQ research-question steps below. This bundle inlines a
small fabricated sample with the same column shape in place of the
%include, then runs the original logic, titles, and footnotes unmodified;

* [jenner-check] inline sample standing in for the %include of
  STAT6250-01_w18-team-9_project1_data_preparation.sas -- values are
  fabricated for testing, not the real ERS figures;
data unemployment_analytic_file;
    length State $2 Area_name $40;
    infile datalines dlm='|';
    input FIPS_Code $ State $ Area_name $ Rural_urban_continuum_code_2013
          Civilian_labor_force_2016 Employed_2016 Unemployed_2016
          Unemployment_rate_2016 Median_Household_2015_Income;
    datalines;
01001|AL|Autauga County, AL|2|25908|24887|1021|3.9|55317
01003|AL|Baldwin County, AL|3|91312|87698|3614|4.0|52735
01005|AL|Barbour County, AL|6|8724|8134|590|6.8|32964
04013|AZ|Maricopa County, AZ|1|2154321|2065876|88445|4.1|56731
06037|CA|Los Angeles County, CA|1|4912345|4630002|282343|5.7|61015
06073|CA|San Diego County, CA|1|1583201|1512044|71157|4.5|66529
12086|FL|Miami-Dade County, FL|1|1301244|1229887|71357|5.5|46338
17031|IL|Cook County, IL|1|2589012|2453321|135691|5.2|58234
36061|NY|New York County, NY|1|1210453|1173224|37229|3.1|82459
48201|TX|Harris County, TX|1|2312098|2201044|111054|4.8|55910
53033|WA|King County, WA|1|1234908|1198734|36174|2.9|78123
08031|CO|Denver County, CO|1|421098|405932|15166|3.6|53637
19153|IA|Polk County, IA|1|249012|240221|8791|3.5|58982
40109|OK|Oklahoma County, OK|1|372018|357904|14114|3.8|46012
55079|WI|Milwaukee County, WI|1|471203|445398|25805|5.5|44988
;
run;


title1
'Research Question 1: What is the mean value for the US unemployment rates by counties in 2015?'
;

title2
'Rationale: This would help provide insights on the US unemployment rates per counties in 2015'
;

footnote1
'Based on the above output, the mean which is the average of all unemployment rates in the US in 2015 is 5.47%. In other words, there are 5.47% of civilian labor force are not being employed during this period.'
;

footnote2
'The lowest minimum rate is 1.70% and the highest rate is 23.50% so we can conclude there is a very huge difference in term of unemploymentrates among counties in 2015. By that, we also see that the unemployment is not equally distributed among the districts.'
;

footnote3
'The unemployment statistics can be seen as an indicator for the following data analysis steps which might help provide insights of the unemployment ratesby states'
;


*
Methodology: Use PROC MEANS to get the descpriptive stats of all the
observations from the temporary dataset created in the corresponding data-prep
file.

Limitations: This methodology does not account for any counties/districts with
missing data.

Possible Follow-up Steps: Carefully review the variables for employment rate,
unemployment rate, and median household income, clean up the missing data and
maybe use an average rate as a proxy for increasing the accuracy.
;

proc means
        min q1 mean q3 max
        data=unemployment_analytic_file
    ;
    var
        Unemployment_rate_2016
    ;
    output
        out=unemployment_analytic_file_temp
    ;
run;
title;
footnote;


title1
'Research Question 2: What are the top twenty counties with the highest mean values of "Median_Household_2015_Income"?'
;

title2
'Rationale: This would help identify the top 20 richest counties in the US.'
;

footnote1
'Based on the above output, we are able to identify the top 20 richest county in the country in case job seekers are looking for a new place for job relocation while still maintaining their household income.'
;

footnote2
'Based on the above output, we are also able to identify most richest counties in term of median house income in 2015 are mostly located in East Coast.'
;

footnote3
'Further analysis to look for geographic patterns is clearly indicated, given such high mean household income in West Coast are only located in Bay Area, California.'
;


*
Methodology: Use PROC PRINT to print just the first twenty observations from
the temporary dataset created in the corresponding dataset file.

Limitations: This methodology does not account for counties with missing data,

Possible Follow-up Steps: More carefully clean the values of the variable
Median_Household_2015_Income so that the means computed do not include any possible
illegal values, and better handle missing data, e.g., by using a previous year's
data or a rolling average of previous years' data as a proxy.
;

proc means
        mean
        noprint
        data=Unemployment_analytic_file
    ;
    class
        Area_name
    ;
    var
        Median_Household_2015_Income
    ;
    output
        out=Unemployment_analytic_file_temp
    ;
run;

proc print
        noobs
        data=Unemployment_analytic_file_temp(obs=20)
    ;
    id
        Area_Name
    ;
    var
        Median_Household_2015_Income
    ;
run;
title;
footnote;


title1
'Research Question 3: What is the distribution of all counties that have unemployment rate in 2016 less than 5.46% and the median househould income greater than $100,000?'
;

title2
'Rationale: This would help job seekers look for any counties that have lower unemployement rates in 2016 and median household income higher than $100,000'
;

footnote1
'Based on the above output, there are only 12 counties in 2016 met conditions where the unemployement rate is less than the national unemployment rate mean and the medidan household income is higher than $100,000'
;


*
Methodology: Use proc freq to create one-way frequency

Limitations: This methodology does not account for any counties/districts with
missing data.

Possible Follow-up: Carefully review the variables for employment rate,
unemployment rate, and median household income, clean up the missing data and
maybe use an average rate as a proxy for increasing the accuracy.
;

proc freq
	data=unemployment_analytic_file
	;
	tables
		Unemployment_rate_2016
	;
	where Unemployment_rate_2016<5.46
		and Rural_urban_continuum_code_2013=1
		and Median_Household_2015_Income>50000
	;
run;
title;
footnote;
