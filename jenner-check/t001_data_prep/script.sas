*******************************************************************************;
**************** 80-character banner for column width reference ***************;
* (set window width to banner width to calibrate line length to 80 characters *;
*******************************************************************************;

* jenner-check adaptation note.
This bundle adapts STAT6250-01_w18-team-9_project1_data_preparation.sas from
stat6250-w18/team-9_project1. The original loads the USDA ERS county-level
Unemployment.xls dataset over the wire via PROC HTTP plus PROC IMPORT,
covering Civilian_labor_force, Employed, Unemployed, and Unemployment_rate
columns for 2007-2016 plus 2015 Median_Household_Income, keyed by FIPS_Code.
Fetching a remote xls at test time is not reproducible, so this bundle
substitutes a small inline DATALINES sample matching the same column shape
and types described in the header comment of the original file below, then
runs the identical PROC SORT nodupkey duplicate check, the identical
KEEP and RETAIN analytic-file DATA step, and the identical PROC MEANS and
PROC SORT logic the original used to build the by-state summary used by the
by_XY analysis file. Everything below this point is the original comments
and logic, unmodified except for the data-loading step;

*
This file prepares the dataset described below for analysis.

[Dataset Name] Employment, Unemployment(2007-2016), and Median Household Income
(2015 only)

[Experimental Units] United States Department of Agriculture Economic Research
Service, County-level Data Sets

[Number of Observations] 3223 (original), 15 (this sample)

[Number of Features] 47

[Data Source]
https://www.ers.usda.gov/webdocs/DataFiles/48747/Unemployment.xls?v=42894

[Data Dictionary] https://www.ers.usda.gov/data-products/county-level-data-sets/

FIPS_Code:Dataset unique identifier, primary key
State:State-County
Area_name:State or County name
Rural_urban_continuum_code_2013:Rural-urban Continuum Code, 2013
Urban_influence_code_2013:Urban Influence Code, 2013
Metro_2013:Metro nonmetro dummy 0=Nonmetro 1=Metro (Based on 2013 OMB
Metropolitan Area delineation)
Civilian_labor_force_2016:Civilian labor force annual average, 2016
Employed_2016:Number employed annual average, 2016
Unemployed_2016:Number unemployed annual average, 2016
Unemployment_rate_2016:Unemployment rate, 2016
Median_Household_2015_Income:Median household Income Annual Average, 2015

[Unique ID Schema] The column "FIPS_Code" is a primary key.
;


* environmental setup;

* create output formats;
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


* [jenner-check] inline sample replacing the PROC HTTP + PROC IMPORT of
  Unemployment.xls -- schema matches the real ERS county file, verified
  against the shipped Unemployment.xls in the source repo. Values below
  are fabricated for testing, not the real ERS figures;
data Unemployment_raw;
    length State $2 Area_name $40;
    infile datalines dlm='|';
    input FIPS_Code $ State $ Area_name $ Rural_urban_continuum_code_2013
          Urban_influence_code_2013 Metro_2013 Civilian_labor_force_2016
          Employed_2016 Unemployed_2016 Unemployment_rate_2016
          Median_Household_2015_Income Unemployment_2015_rate;
    datalines;
01001|AL|Autauga County, AL|2|2|1|25908|24887|1021|3.9|55317|4.1
01003|AL|Baldwin County, AL|3|2|1|91312|87698|3614|4.0|52735|4.2
01005|AL|Barbour County, AL|6|6|0|8724|8134|590|6.8|32964|7.1
04013|AZ|Maricopa County, AZ|1|1|1|2154321|2065876|88445|4.1|56731|4.3
06037|CA|Los Angeles County, CA|1|1|1|4912345|4630002|282343|5.7|61015|6.0
06073|CA|San Diego County, CA|1|1|1|1583201|1512044|71157|4.5|66529|4.6
12086|FL|Miami-Dade County, FL|1|1|1|1301244|1229887|71357|5.5|46338|5.8
17031|IL|Cook County, IL|1|1|1|2589012|2453321|135691|5.2|58234|5.4
36061|NY|New York County, NY|1|1|1|1210453|1173224|37229|3.1|82459|3.3
48201|TX|Harris County, TX|1|1|1|2312098|2201044|111054|4.8|55910|5.0
53033|WA|King County, WA|1|1|1|1234908|1198734|36174|2.9|78123|3.0
08031|CO|Denver County, CO|1|1|1|421098|405932|15166|3.6|53637|3.8
19153|IA|Polk County, IA|1|1|1|249012|240221|8791|3.5|58982|3.7
40109|OK|Oklahoma County, OK|1|1|1|372018|357904|14114|3.8|46012|4.0
55079|WI|Milwaukee County, WI|1|1|1|471203|445398|25805|5.5|44988|5.7
;
run;


* setup environmental parameters;
%let inputDatasetURL =
https://github.com/stat6250/team-9_project1/blob/master/Unemployment.xls?raw=true
;


* check raw Unemployment dataset for duplicates with respect to its primary key;
proc sort
        nodupkey
        data=Unemployment_raw
        dupout=Unemployment_raw_dups
        out=_null_
    ;
    by FIPS_Code
    ;
run;


*
build analytic dataset from Unemployment dataset with the least number of
columns and minimal cleaning/transformation needed to address research
questions in corresponding data-analysis files;
data unemployment_analytic_file;
    retain
        FIPS_Code
        State
        Area_name
        Rural_urban_continuum_code_2013
        Urban_influence_code_2013
        Metro_2013
        Civilian_labor_force_2016
        Employed_2016
        Unemployed_2016
        Unemployment_rate_2016
        Median_Household_2015_Income
        Unemployment_2015_rate
    ;
    keep
        FIPS_Code
        State
        Area_name
        Rural_urban_continuum_code_2013
        Urban_influence_code_2013
        Metro_2013
        Civilian_labor_force_2016
        Employed_2016
        Unemployed_2016
        Unemployment_rate_2016
        Median_Household_2015_Income
        Unemployment_2015_rate
    ;
    set Unemployment_raw;
run;


*
Use proc means to study the unemployment rate and median household
income of state, and output the results to a temporary dataset, and use PROC
SORT to extract and sort just the means the temporary dateset, which will be
used as part of data analysis by XY.
;

proc means
        mean
        noprint
        data=unemployment_analytic_file
    ;
    class
        State
    ;
    var
        Median_Household_2015_Income Unemployment_2015_rate
    ;
    output
        out=unemployment_analytic_file_temp
    ;
run;

proc sort
        data=unemployment_analytic_file_temp(where=(_STAT_="MEAN"))
    ;
    by
        descending Unemployment_2015_rate
    ;
run;


*
Use PROC SORT to descending the column "Unemployment_rate_2016"
and output the results to Unemployment analytic temp1 which is different
to other teammate by LS.
;

proc sort
        data=Unemployment_analytic_file
        out=Unemployment_analytic_file_temp1
    ;
    by
        descending Unemployment_rate_2016
    ;
run;


*
Use PROC SORT to descending Median_Household_2015_Income by YY
;

proc sort
        data=Unemployment_analytic_file_temp(where=(_STAT_="MEAN"))
    ;
    by
        descending Median_Household_2015_Income
    ;
run;

proc print data=unemployment_analytic_file_temp1;
run;
