/* Adapted from KNN in nwr5103/SAS.
   K-nearest-neighbors fish species classifier built from scratch with
   PROC SQL (pairwise Euclidean distance) + PROC FREQ (neighbor voting).
   sashelp.fish is not available on Jenner (PROC CONTENTS on it errors with
   "Dataset not found", unlike e.g. sashelp.class), so this bundle seeds the
   same Bream/Perch rows and columns (species/weight/height) that
   sashelp.fish ships, from the public Fish Market dataset, via DATALINES.
   Everything downstream is the author's unmodified classifier logic.
   Also removed a zero-width space (U+200B) before "data combine;" that
   otherwise breaks parsing, and the two illustrative PROC SGPLOT/ODS
   graphics blocks (visualization only, not part of the classifier logic). */

/* Mock stand-in for sashelp.fish, limited to Bream and Perch (same species
   this script filters to) with real Fish Market dataset weight/height values. */
data fish;
input species $ weight height;
datalines;
Bream 242.0 11.52
Bream 290.0 12.48
Bream 340.0 12.3778
Bream 363.0 12.73
Bream 430.0 12.444
Bream 450.0 13.6024
Bream 500.0 14.1795
Bream 390.0 12.67
Bream 450.0 13.6
Bream 500.0 14.2
Bream 475.0 14.7442
Bream 500.0 15.4686
Bream 500.0 13.6024
Bream 340.0 12.444
Bream 600.0 15.438
Bream 600.0 15.633
Bream 700.0 15.7936
Bream 700.0 16.2405
Bream 610.0 15.1285
Bream 650.0 15.435
Bream 575.0 14.2718
Bream 685.0 15.9936
Bream 620.0 15.315
Bream 680.0 16.5409
Bream 700.0 15.8087
Bream 725.0 16.5
Bream 720.0 16.36
Bream 714.0 15.5766
Bream 850.0 17.1146
Bream 1000.0 17.3273
Bream . 15.4053
Perch 5.9 3.5666
Perch 32.0 5.6725
Perch 40.0 6.096
Perch 51.5 6.792
Perch 70.0 6.891
Perch 100.0 7.5344
Perch 78.0 7.7204
Perch 80.0 6.939
Perch 85.0 7.7957
Perch 85.0 7.7957
Perch 110.0 8.1454
Perch 115.0 8.2536
Perch 125.0 8.5376
Perch 130.0 8.3936
Perch 120.0 7.7178
Perch 120.0 8.5388
Perch 130.0 8.1288
Perch 135.0 8.5476
Perch 110.0 7.7957
Perch 130.0 8.7568
Perch 150.0 8.988
Perch 145.0 9.1364
Perch 150.0 9.1836
Perch 170.0 9.3182
Perch 225.0 9.6586
Perch 145.0 8.917
Perch 188.0 9.144
Perch 180.0 9.3
Perch 197.0 9.7256
Perch 218.0 9.7818
;
run;

/*only working with these two variables*/
data fish;
set fish;
keep species weight height;
run;

/*Understanding the data*/
/*look at the distribution*/
proc means data=fish nmiss n mean std min max; /*computes the summary statistics of the two features: weight and height*/
var weight height;
class species;
run;

/*Cleaning up the data*/
/*When we performed a proc means, we found that bream has a missing value, we have
to handlein order to use KNN. Thus, we will treat the missing value by using the average weight of bream.*/
data fish2;
set fish;
if species = 'Bream' and weight = . then weight = 626;
keep species weight height;
run;

/* Splitting into Train/Test*/
data fish_train fish_test_temp1;
set fish2;
rand = ranuni(100);
if rand <= 0.8 then output fish_train;
else output fish_test_temp1;
run;

data fish_test;
set fish_test_temp1;
num = _n_;
run;
/*code below finds the three closest species for each fish in the test set*/
proc sql;
create table combine_temp1 as
select a.num, a.species as species_true,
       b.species as species_neighbor,
       sqrt((a.weight - b.weight)**2 +
            (a.height - b.height)**2
            ) as distance
from fish_test a, fish_train b
order by a.num, distance;
quit;

data combine;
set combine_temp1;
by num distance;
if first.num then i = 0;
i + 1;
if i <= 3;
run;

proc freq data=combine noprint;
table species_neighbor / out = fish_freq;
by num species_true;
run;

proc sort data=fish_freq; by num count; run;

data fish_freq2;
set fish_freq;
by num count;
if last.num;

if species_true = species_neighbor then match = "Y";
else match = "N";
run;

proc freq data=fish_freq2;
table species_true*match / norow nocol nopercent;
run;
