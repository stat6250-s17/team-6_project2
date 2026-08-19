* Adapted from the PROC MEANS class-by-City averaging in
  STAT6250-02_s17-team-6_project2_data_preparation.sas and the top-10-rent /
  lowest-crime-rate research questions in
  STAT6250-02_s17-team-6_project2_data_analysis_by_YY.sas. costlivingAM.xls
  and costlivingNZ.xls (normally PROC HTTP + PROC IMPORT dbms=xls) are
  supplied as a small inline sample, values sampled from the repo's own
  data/costlivingAM.xls and data/costlivingNZ.xls;

data costlivingAM_raw;
    length Country $20 City $20;
    input Country & $20.  City & $20.  Cappuccino Cinema Wine Gasoline Avg_Rent
          Avg_Disposable_Income Movehu_Rating Purchase_Power Health_Care
          Pollution Quality_of_Life Crime_Rating;
    datalines;
Spain  Malaga  1.6 6.42 5.13 1.19 561.16 1204.32 84.34 47.29 65.28 22.28 79.26 13.56
Spain  Marbella  1.72 8.02 4.28 1.29 890.16 1104.48 79.83 40.79 58.33 21.06 72.24 15.62
Japan  Tokyo  4.32 15.53 7.29 1.28 990.85 2382.98 87.6 66.28 74.31 39.97 78.32 20.53
Hong Kong  HongKong  3.85 10.0 27.16 2.18 2299.62 1621.13 76.95 24.56 76.56 51.44 65.62 33.02
United States  New York  2.58 8.5 9.81 0.69 3268.84 2530.09 90.53 55.56 51.39 12.01 61.94 47.33
United States  Chicago  2.45 7.85 7.85 0.71 1634.42 2111.35 83.01 66.77 62.92 22.98 80.71 54.52
;
run;

data costlivingNZ_raw;
    length Country $20 City $20;
    input Country & $20.  City & $20.  Cappuccino Cinema Wine Gasoline Avg_Rent
          Avg_Disposable_Income Movehu_Rating Purchase_Power Health_Care
          Pollution Quality_of_Life Crime_Rating;
    datalines;
Switzerland  Geneva  2.8 12.94 10.49 1.28 2607.95 3917.72 83.27 61.22 74.88 29.43 82.76 54.36
Germany  Aachen  2.62 8.5 5.79 1.35 646.67 2199.14 87.36 78.28 74.31 15.4 82.87 21.75
;
run;

* combine costlivingAM and costlivingNZ data vertically into a single dataset;
data costliving_combined;
    set costlivingAM_raw costlivingNZ_raw;
run;

*Use PROC MEANS to compute the mean of Avg_Rent and Crime_Rating for City,
and output the results to a temporary dataset. And then,use PROC SORT
to extract and sort the temporary dateset,which will be used as part
of data analysis by YY.
;
proc means
        mean
        noprint
        data=costliving_combined
    ;
    class
        City
    ;
    var
        Avg_Rent
        Crime_Rating
    ;
    output
        out=costliving_combined_temp
    ;
run;

proc sort
        data=costliving_combined_temp(where=(_STAT_="MEAN"))
        out=Avg_Rent_sorted
    ;
    by
        descending Avg_Rent
    ;
run;

proc sort
        data=costliving_combined_temp(where=(_STAT_="MEAN"))
        out=Crime_Rating_sorted
    ;
    by
        Crime_Rating
    ;
run;

title1
'Highest average rent by city'
;

proc print
        data=Avg_Rent_sorted(obs=5)
    ;
    id
        city
    ;
    var
        Avg_rent
    ;
run;

title;

title1
'Lowest crime rate by city'
;

proc print
        data=Crime_Rating_sorted(obs=5)
    ;
    id
        City
    ;
    var
        Crime_Rating
    ;
run;

proc means data=Crime_Rating_sorted;
    var
        Crime_Rating
    ;
run;

title;
