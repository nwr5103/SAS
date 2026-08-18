/* Adapted from base (Natalie Rodriguez) in nwr5103/SAS.
   Self-contained DATA step exercising MAX/MIN/MEDIAN/RANUNI/SQRT/SUM --
   no external data or path edits needed. RANUNI seed changed from 0 (clock-seeded,
   non-reproducible) to a fixed seed so the captured run is reproducible. */

data Math_functions;
v1=21; v2=42; v3=13; v4=10; v5=29;
/* Get Maximum value */
max_val = MAX(v1,v2,v3,v4,v5);
/* Get Minimum value */
min_val = MIN (v1,v2,v3,v4,v5);
/* Get Median value */
med_val = MEDIAN (v1,v2,v3,v4,v5);
/* Get a random number */
rand_val = RANUNI(20260817);
/* Get Square root of sum of the values */
SR_val= SQRT(sum(v1,v2,v3,v4,v5));
proc print data = Math_functions noobs;
run;
