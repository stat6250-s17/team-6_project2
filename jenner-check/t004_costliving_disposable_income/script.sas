* Adapted from the "do US cities have higher disposable income" research
  question in STAT6250-02_s17-team-6_project2_data_analysis_by_YY.sas and the
  PROC FORMAT / costliving_combined / disposable_income_analysis logic in
  STAT6250-02_s17-team-6_project2_data_preparation.sas. The two costliving
  sources (normally pulled over the wire with PROC HTTP + PROC IMPORT
  dbms=xls from costlivingAM.xls / costlivingNZ.xls) are supplied here as a
  small inline sample spanning all four disposable-income bins, values
  sampled from the repo's own data/costlivingAM.xls and data/costlivingNZ.xls;

proc format;
    value $country_bins
        "United States"="United State"
        other="Not United State"
    ;
    value Avg_Disposable_Income_bins
        low-<536="Q1 Avg_Disposable_Income "
        537-<1535="Q2 Avg_Disposable_Income "
        1536-<2055="Q3 Avg_Disposable_Income "
        2056-high="Q4 Avg_Disposable_Income "
    ;
run;

data costlivingAM_raw;
    length Country $20 City $20;
    input Country $ City $ Cappuccino Cinema Wine Gasoline Avg_Rent
          Avg_Disposable_Income Movehu_Rating Purchase_Power Health_Care
          Pollution Quality_of_Life Crime_Rating;
    datalines;
Albania Tirana 0.85 3.12 4.26 1.27 426.24 285.76 69.78 17.8 44.44 80.84 36.81 47.99
Bangladesh Dhaka 1.31 2.09 9.17 0.77 312.91 295.54 71.58 21.32 20.83 62.14 13.48 59.06
Argentina BuenosAires 2.08 5.48 3.94 0.89 590.75 657.33 77.29 29.29 79.17 47.26 39.78 59.46
Australia Adelaide 2.49 11.42 10.08 0.95 1382.26 2911.69 87.29 72.03 56.25 12.01 91.54 41.32
;
run;

data costlivingNZ_raw;
    length Country $20 City $20;
    input Country & $20.  City & $20.  Cappuccino Cinema Wine Gasoline Avg_Rent
          Avg_Disposable_Income Movehu_Rating Purchase_Power Health_Care
          Pollution Quality_of_Life Crime_Rating;
    datalines;
United States  New York  2.58 8.5 9.81 0.69 3268.84 2530.09 90.53 55.56 51.39 12.01 61.94 47.33
United States  Chicago  2.45 7.85 7.85 0.71 1634.42 2111.35 83.01 66.77 62.92 22.98 80.71 54.52
Switzerland  Geneva  2.8 12.94 10.49 1.28 2607.95 3917.72 83.27 61.22 74.88 29.43 82.76 54.36
Netherlands  Amsterdam  2.09 8.52 4.26 1.45 1513.16 1747.59 84.0 47.18 68.06 53.42 72.85 29.76
;
run;

* combine costlivingAM and costlivingNZ data vertically into a single dataset;
data costliving_combined;
    set costlivingAM_raw costlivingNZ_raw;
run;

data disposable_income_analysis;
    set costliving_combined;
    keep Country Avg_disposable_income;
    format Country country_bins.;
run;

title1
'Disposable income summary by US vs. non-US cities'
;

proc means
        min q1 median q3 max
        data=costliving_combined
    ;
    var
        Avg_Disposable_Income
    ;
    output out=disposable_income_summary
    ;
run;

proc freq
        data=disposable_income_analysis
    ;
    table
        country*avg_disposable_income / missing norow nocol nopercent;
    format
        country $country_bins.
        avg_disposable_income avg_disposable_income_bins.
    ;
run;

title;
