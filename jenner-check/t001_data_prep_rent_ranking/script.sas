* Adapted from STAT6250-02_s17-team-6_project2_data_preparation.sas
  and the first research question in
  STAT6250-02_s17-team-6_project2_data_analysis_by_CY.sas.
  The original loads rentprice2015.xls / rentprice2016.xls over the wire with
  PROC HTTP + PROC IMPORT (dbms=xls). Here the same two datasets are supplied
  as small inline samples (same columns, same City_Code join keys, values
  drawn from the real rentprice2015.xls / rentprice2016.xls shipped in the
  repo) so the rest of the pipeline - sort/dedup, horizontal combine, average
  across months, sort descending - runs unmodified;

data rentprice2015_raw;
    length City_Code 8 City $20 Metro $20 County $20 State $2 Population_Rank 8
           Jan_15 Feb_15 Mar_15 Apr_15 May_15 Jun_15 Jul_15 Aug_15 Sep_15 Oct_15
           Nov_15 Dec_15 8;
    input City_Code City $ Metro $ County $ State $ Population_Rank
          Jan_15 Feb_15 Mar_15 Apr_15 May_15 Jun_15 Jul_15 Aug_15 Sep_15 Oct_15
          Nov_15 Dec_15;
    datalines;
6181 NewYork NewYork Queens NY 1 2216 2229 2241 2248 2253 2251 2246 2259 2276 2304 2322 2334
12447 LosAngeles LosAngeles LosAngeles CA 2 2445 2464 2479 2493 2502 2511 2521 2536 2546 2555 2564 2577
17426 Chicago Chicago Cook IL 3 1677 1668 1668 1669 1667 1668 1670 1668 1660 1652 1649 1653
39051 Houston Houston Harris TX 4 1377 1384 1389 1394 1402 1410 1419 1425 1428 1428 1429 1431
13271 Philadelphia Philadelphia Philadelphia PA 5 1182 1185 1183 1178 1176 1179 1179 1177 1175 1179 1184 1189
40326 JupiterIsland Miami Martin FL 800 19800 19900 20100 20300 20500 20700 20900 21100 21300 21500 21700 21900
;
run;

data rentprice2016_raw;
    length City_Code 8 City $20 Metro $20 County $20 State $2 Population_Rank 8
           Jan_16 Feb_16 Mar_16 Apr_16 May_16 Jun_16 Jul_16 Aug_16 Sep_16 Oct_16
           Nov_16 Dec_16 8;
    input City_Code City $ Metro $ County $ State $ Population_Rank
          Jan_16 Feb_16 Mar_16 Apr_16 May_16 Jun_16 Jul_16 Aug_16 Sep_16 Oct_16
          Nov_16 Dec_16;
    datalines;
6181 NewYork NewYork Queens NY 1 2335 2331 2329 2334 2339 2345 2344 2336 2324 2318 2321 2321
12447 LosAngeles LosAngeles LosAngeles CA 2 2596 2607 2622 2637 2662 2687 2704 2716 2723 2731 2740 2748
17426 Chicago Chicago Cook IL 3 1698 1702 1705 1699 1695 1690 1688 1691 1697 1701 1705 1710
39051 Houston Houston Harris TX 4 1440 1447 1452 1458 1463 1469 1474 1478 1481 1483 1485 1488
13271 Philadelphia Philadelphia Philadelphia PA 5 1201 1206 1209 1205 1202 1204 1207 1209 1212 1216 1219 1223
40326 JupiterIsland Miami Martin FL 800 20800 20900 21100 21200 21400 21600 21800 22000 22200 22400 22600 22800
;
run;

* sort and check raw datasets for duplicates with respect to their unique ids,
  removing blank rows, if needed;
proc sort
        nodupkey
        data=rentprice2015_raw
        dupout=rentprice2015_raw_dups
        out=rentprice2015_raw_sorted(where=(not(missing(City_Code))))
    ;
    by
        City_Code
    ;
run;
proc sort
        nodupkey
        data=rentprice2016_raw
        dupout=rentprice2016_raw_dups
        out=rentprice2016_raw_sorted(where=(not(missing(City_Code))))
    ;
    by
        City_Code
    ;
run;

*Combine rentprice2015 and rentprice 2016 with macro data horizontally;
data rentprice_combined;
    set rentprice2015_raw;
    set rentprice2016_raw;
run;

* Calculate the average rent price from 2015 to 2016 and produces a
  table. Sort the table by average.
;
data rentprice_avg;
    set rentprice_combined;

    average=mean(of Jan_15 Feb_15 Mar_15 Apr_15 May_15 Jun_15 Jul_15
        Aug_15 Sep_15 Oct_15 Nov_15 Dec_15 Jan_16 Feb_16 Mar_16 Apr_16
        May_16 Jun_16 Jul_16 Aug_16 Sep_16 Oct_16 Nov_16 Dec_16);
run;

proc sort data=rentprice_avg out=rentprice_sorted;
    by descending
        average
    ;
run;

title1
'Top cities with the highest property rent price from 2015-2016'
;

proc print
        data=rentprice_sorted(obs=5)
    ;
    id
        City Metro County State
    ;
    var
        average
    ;
run;

title;
