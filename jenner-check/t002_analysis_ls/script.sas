*******************************************************************************;
**************** 80-character banner for column width reference ***************;
* (set window width to banner width to calibrate line length to 80 characters *;
*******************************************************************************;

* jenner-check adaptation note.
This bundle adapts STAT6250-01_w18-team-9_project1_data_analysis_by_LS.sas
from stat6250-w18/team-9_project1. The original starts with a %include of the
teams data-preparation file (which itself pulls Unemployment.xls over the
wire) to build unemployment_analytic_file, then runs the PROC MEANS and
PROC SORT plus PROC PRINT research-question steps below. This bundle inlines
a small fabricated sample with the same column shape in place of the
%include, then runs the original PROC MEANS / PROC SORT / PROC PRINT logic,
titles, and footnotes unmodified;

* [jenner-check] inline sample standing in for the %include of
  STAT6250-01_w18-team-9_project1_data_preparation.sas -- values are
  fabricated for testing, not the real ERS figures;
data unemployment_analytic_file;
    length State $2 Area_name $40;
    infile datalines dlm='|';
    input FIPS_Code $ State $ Area_name $ civilian_labor_force_2016
          Employed_2016 Unemployed_2016 unemployment_rate_2016
          Median_Household_2015_Income Unemployment_2015_rate;
    datalines;
01001|AL|Autauga County, AL|25908|24887|1021|3.9|55317|4.1
01003|AL|Baldwin County, AL|91312|87698|3614|4.0|52735|4.2
01005|AL|Barbour County, AL|8724|8134|590|6.8|32964|7.1
04013|AZ|Maricopa County, AZ|2154321|2065876|88445|4.1|56731|4.3
06037|CA|Los Angeles County, CA|4912345|4630002|282343|5.7|61015|6.0
06073|CA|San Diego County, CA|1583201|1512044|71157|4.5|66529|4.6
12086|FL|Miami-Dade County, FL|1301244|1229887|71357|5.5|46338|5.8
17031|IL|Cook County, IL|2589012|2453321|135691|5.2|58234|5.4
36061|NY|New York County, NY|1210453|1173224|37229|3.1|82459|3.3
48201|TX|Harris County, TX|2312098|2201044|111054|4.8|55910|5.0
53033|WA|King County, WA|1234908|1198734|36174|2.9|78123|3.0
08031|CO|Denver County, CO|421098|405932|15166|3.6|53637|3.8
19153|IA|Polk County, IA|249012|240221|8791|3.5|58982|3.7
40109|OK|Oklahoma County, OK|372018|357904|14114|3.8|46012|4.0
55079|WI|Milwaukee County, WI|471203|445398|25805|5.5|44988|5.7
;
run;


title1
'Research Question: What is the basic information about the civilian_labor_force_2016 and the unemployment_rate_2016?'
;

title2
'Rationale: This should help providing the basic number about these two column, which can compare with the specific area or state.'
;

footnote1
'Based on the above output, the minimum of civilian labor force in 2016 is 92.0, the maximum is 5043254.0 and mean is 49662.4.'
;

footnote2
'Moreover, we can see that the minimum of unemployment rate in 2016 is 1.70%, the maximum is 23.5 and mean is 5.5%.'
;

footnote3
'Further analysis to look for the relationship between the civilian labor force and the unemployment rate.'
;
*
Methodology: Compute five-number summaries about the civilian labor force
and the unemployment rate.

Limitations:  This methodology does not account for state with missing data,
nor does it attempt to validate data in any way.

Possible Follow-up Steps:  More carefully clean the values of the variable
Unemployment_rate_2016 and civilian_labor_force so that the statistics computed
do not include anypossible illegal values, and better handle missing data.
;

proc means
		min q1 mean q3 max
		maxdec=1
		data=unemployment_analytic_file
	;
	var
		civilian_labor_force_2016
		unemployment_rate_2016
	;
	output
		out=unemployment_analytic_file_temp
	;
run;
title;
footnote;


title1
'Research Question: What are the top twenty area with the highest values of "Unemployment_rate_2016"?'
;

title2
'Rationale: This should help the government to identify the counties in the most need of improving employment level based upon Unemployment rate at the closest year.'
;

footnote1
'Based on the above output, Imperial county in CA has the highest unemployment rate(2016) of 23.50%, and this is over the mean value about 18.00%.'
;

footnote2
'Moreover, we can see that the range of the top twenty high level unemployment rate counties is 6.70%, which is 16.80-23.50%.'
;

footnote3
'Further analysis to look for the reason of the high unemployment rate counties, such as location or the relationship between the unemployment rate and number.'
;
*
Methodology: Use PORC SORT to decending the column "Unemployment_rate_2016",
and Use PROC PRINT to print just the first twenty observations from
the dataset file.

Limitations: If there are duplicate values with respect to the columns
specified, thenrows are typically moved around as little as possible,
meaning that they willremain in the same order as in the original dataset.

Possible Follow-up Steps: More carefully clean the duplicate values of
the variableunemployment rate before we submit this code, do some
noduplicate checks in data prep file.
;

proc sort
        data=unemployment_analytic_file
		out=unemployment_analytic_file_temp1
    ;
    by
        descending unemployment_rate_2016
    ;
run;

proc print
        data=unemployment_analytic_file_temp1(obs=20)
    ;
    var
		Area_Name
		Unemployed_2016
        unemployment_rate_2016
    ;
run;
title;
footnote;


title1
'Research Question: What are the range of the unemployment rate at 2016 for each state?'
;

title2
'Rationale: This should help the government to identify the difference of unemployment rate(2016) in each state, which may deal with the unemployment issue in specific place.'
;

footnote1
'Based on the above output, CA has the biggest range of unemployment rate(2016) of 20.50%, which show big difference of unemployment issue between the differnent area in CA.'
;

footnote2
'Moreover, we can see that the states which have many N obs(>20), their range always equal or larger than 3.0%.'
;

footnote3
'Further analysis to look for the reason of the high unemployment rate, why the same state will have a big difference of unemployment rate, such location, education and race.'
;
*
Methodology: Use PORC MEANS to max, min and range the data of
"Unemployment_rate_2016" for "state" and output the results
to a temporary dataset.

Limitations:  This methodology does not account for state with
missing data, nor does it attempt to validate data in any way.

Possible Follow-up Steps:  More carefully clean the values of
the variable Unemployment_rate_2016 so that the statistics computed
do not include any possible illegal values, and better handle
missing data.
;

proc means
		max
		min
		range
		maxdec=1
		data=unemployment_analytic_file
	;
	class
		state
	;
	var
		unemployment_rate_2016
	;
	output
		out=unemployment_analytic_file_temp
	;
run;
title;
footnote;
