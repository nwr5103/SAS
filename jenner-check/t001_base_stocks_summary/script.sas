/* Adapted from base (Natalie Rodriguez) in nwr5103/SAS.
   Runs the sashelp.stocks tour unmodified in logic: sort, descending sort,
   contents, means, correlation, where-filter, and PROC SQL selects/group-by.
   No path or libname edits needed -- sashelp.stocks is a built-in dataset. */

/* importing */
data IBM;
set sashelp.stocks;
run;
/* sorting */
proc sort data=IBM;
by high;
run;
/* sorting in descending order */
proc sort data=IBM;
by descending high;
run;
/* display column names and variable */
proc contents data=ibm;
run;
/* finding means */
proc means data=ibm;
run;
/* finding correlation btwn all the numeric variables */
PROC CORR DATA=ibm;
    VAR Close High
Low
Open
Volume;
RUN;


/* using where */
data max_volume;
set ibm;
where volume >80000000;
run;
/* selecting certain column */
proc sql;
select close, high, low from ibm;
run;
/* display dataset */
proc sql;
select * FROM ibm;
run;
/* using group by */
proc sql;
select stock as stock_natalie, max(open) as max_natalie from ibm group by stock;
run;
/* using where in proc sql */
proc sql;
select stock, volume from ibm where volume >80000000;
run;

/* frequency */
proc freq data=ibm;
table stock;
run;

/* filter the columns */
proc print data=ibm;
 var high close;
 run;
/*  keep */
data high_close;
set ibm;
keep high close;
proc print;
run;
/* drop */
data natalie;
set ibm;
drop
Low
Date
Open
Stock
Volume;
proc print;
run;
/* if else */
data popular_stock;
set ibm;
if volume >80000000 then natalie="popular_stock";
else natalie="unpopular";
run;
/* if then */
data volume_stock;
set ibm;
if volume <10000000 then stock_volume= "lowest";
else if volume <40000000 and volume >10000000 then stock_volume= "medium";
else if volume <60000000 and volume>40000000 then stock_volume= "high";
else if volume >60000000 then stock_volume= "highest";
run;
