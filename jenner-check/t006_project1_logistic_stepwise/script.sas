/* Adapted from PROJECT1.sas (Credit Risk Case Study) in nwr5103/SAS.
   Covers the case study's stepwise-selection logistic regression: a
   60/40 train/validation split (kept as the author wrote it, one
   RANUNI-seeded split) followed by PROC LOGISTIC with SELECTION=STEPWISE,
   SLENTRY/SLSTAY, DETAILS, LACKFIT, and an OUTPUT step with predicted
   probabilities and confidence limits. The original reads target.credit
   from a hardcoded LIBNAME (/home/u45131587/PROJECT); here target.credit is
   seeded with 37 rows of synthetic credit-bureau features and a binary
   TARGET outcome (same column names/roles the MODEL statement expects) so
   the author's stepwise-selection logic runs unmodified. Also dropped the
   OUTPUT statement's PREDPROB=(individual crossvalidate) sub-option -- a
   real, documented PROC LOGISTIC option Jenner doesn't yet support -- while
   keeping p=/lower=/upper= (still real predicted-probability output), and
   fixed a typo in the author's own split logic (ELSE OUPUT -> OUTPUT) that
   otherwise fails to compile. */

data target.credit;
   input target BanruptcyInd CollectCnt DerogCnt InqCnt06 InqFinanceCnt24
         InqTimeLast TL50UtilCnt TL75UtilCnt TLBadCnt24 TLBadDerogCnt
         TLBalHCPct TLCnt TLCnt03 TLCnt12 TLCnt24 TLDel3060Cnt24 TLDel60Cnt
         TLDel60Cnt24 TLDel60CntAll TLDel90Cnt24 TLMaxSum TLOpen24Pct
         TLOpenPct TLSatCnt TLSatPct TLSum TLTimeFirst TLTimeLast;
   datalines;
0 0 2 0 5 0 6.4 4.85 4.48 2 2 0.69 8 1 4 9 1 1 0 2 1 37133 0.18 0.58 2 0.21 21176.5 31.6 4.4
0 0 0 1 0 0 6.4 3.89 1.95 1 1 0.26 14 3 2 4 1 2 0 1 1 27947 0.37 0.43 3 0.89 20324.4 131.2 30.8
1 1 2 0 1 3 5.3 3.8 4.49 1 2 0.6 4 1 4 3 2 2 1 3 0 14816 0.75 0.36 11 0.39 23771.8 47.5 55.9
1 1 3 3 4 3 6.7 3.65 5.37 2 2 0.25 15 3 4 9 0 2 0 3 2 19267 0.71 0.86 9 0.69 5030.5 22.1 20.6
1 0 3 3 5 2 4.9 3.05 1.44 2 2 0.23 8 0 3 1 1 2 2 2 2 48346 0.32 0.83 14 0.78 1934.3 125.4 55.5
0 0 3 1 5 2 3.6 4.72 5.64 1 1 0.52 12 1 1 6 0 2 2 1 1 25255 0.37 0.28 10 0.63 5942.2 166.2 26.1
0 0 3 2 1 2 11.0 1.87 2.57 0 1 0.18 12 2 3 0 1 2 1 2 1 21794 0.66 0.5 2 0.26 27887.6 61.8 16.9
0 0 0 3 4 0 5.6 1.43 3.77 1 2 0.22 3 0 6 10 1 1 0 2 2 25759 0.66 0.76 3 0.49 26209.0 234.2 40.4
1 1 2 0 6 3 11.8 1.77 5.57 2 1 0.17 10 3 2 8 0 2 2 1 1 21322 0.66 0.12 8 0.86 26274.0 85.0 37.7
0 0 1 0 3 1 1.1 2.07 5.79 0 2 0.66 15 2 5 0 1 0 1 0 2 27149 0.29 0.8 9 0.86 25848.3 201.3 2.2
1 1 2 0 1 3 4.0 2.81 1.42 1 0 0.39 15 2 4 1 2 0 2 1 1 37532 0.13 0.46 3 0.6 10415.7 223.1 51.4
0 0 3 3 4 2 5.3 6.05 2.69 0 2 0.2 13 0 0 10 2 1 1 3 1 20594 0.69 0.59 2 0.56 14581.1 82.6 13.6
1 0 2 1 6 2 4.7 1.17 4.58 1 2 0.2 16 2 1 0 0 1 0 3 0 24766 0.33 0.67 15 0.64 21023.5 39.9 21.6
1 0 2 3 0 2 7.2 7.72 1.08 2 2 0.75 3 0 0 6 2 0 2 0 0 14544 0.43 0.78 1 0.63 16541.5 125.5 5.1
0 0 1 1 1 2 5.2 5.52 1.14 2 1 0.43 16 0 3 4 1 2 1 2 0 10412 0.37 0.63 11 0.77 23431.1 83.4 23.5
1 0 2 3 4 2 5.7 4.83 5.25 0 2 0.35 15 0 0 1 1 1 1 0 1 11186 0.48 0.2 4 0.38 20650.4 111.4 18.0
1 0 1 1 6 1 0.8 6.03 4.11 0 2 0.52 15 1 4 8 1 0 2 3 2 39660 0.58 0.31 2 0.45 15443.6 192.6 50.0
0 1 1 1 3 1 2.6 1.36 4.79 0 0 0.58 14 0 1 8 2 0 0 2 1 41768 0.32 0.22 9 0.44 18084.3 218.7 59.8
0 0 1 2 0 3 1.9 2.76 1.7 0 0 0.16 12 3 4 3 1 1 0 2 0 28817 0.2 0.4 9 0.54 7439.0 86.7 41.0
0 0 2 1 1 0 4.0 1.04 3.5 1 1 0.68 13 1 5 1 1 0 1 0 1 14721 0.52 0.17 7 0.49 25850.9 56.2 46.6
1 1 2 2 2 2 4.2 1.97 3.4 1 1 0.5 6 3 5 5 2 1 0 1 2 25169 0.69 0.77 6 0.26 663.6 123.2 54.9
0 0 3 0 1 3 10.9 3.37 1.17 1 1 0.79 7 3 3 5 1 1 0 2 0 41086 0.47 0.21 9 0.78 1298.4 165.0 37.8
0 0 0 0 5 3 7.8 3.5 3.04 2 1 0.52 19 0 2 10 1 1 0 2 1 25049 0.71 0.43 1 0.75 14385.8 64.8 9.7
0 0 0 0 4 2 9.8 4.22 2.37 2 0 0.77 4 0 1 6 2 0 2 3 2 34113 0.66 0.8 9 0.72 23532.3 17.3 39.6
0 1 1 2 0 1 8.0 5.83 5.12 0 2 0.7 18 3 4 8 2 1 2 0 2 8218 0.4 0.75 9 0.24 13271.2 143.0 40.4
1 1 3 1 1 3 7.9 4.19 4.61 0 2 0.82 15 0 4 10 2 1 0 2 0 47287 0.42 0.8 1 0.29 28638.8 95.7 59.9
1 0 1 1 5 2 3.9 1.73 2.2 1 0 0.39 10 2 1 5 1 0 2 2 0 48224 0.74 0.83 4 0.41 29601.1 35.0 27.2
0 0 0 3 6 0 1.4 2.61 5.86 2 2 0.78 15 2 0 7 0 0 1 3 2 45222 0.89 0.65 11 0.52 28532.1 179.8 22.0
0 0 0 3 0 3 1.2 2.19 4.03 2 2 0.15 14 1 3 1 1 2 2 3 2 32159 0.86 0.46 6 0.39 14228.1 33.9 56.9
0 0 0 1 5 3 7.4 5.71 1.5 0 2 0.65 13 2 0 4 0 1 0 2 2 37620 0.86 0.55 12 0.85 11349.0 230.3 57.8
1 0 3 2 3 3 3.4 5.8 1.71 1 2 0.46 19 1 3 7 1 1 2 3 0 21443 0.67 0.39 9 0.38 29813.4 103.4 34.1
0 0 1 3 4 0 8.8 5.68 1.47 1 2 0.82 3 1 1 0 1 2 0 0 2 20548 0.84 0.68 7 0.9 7167.8 65.1 4.8
1 0 2 3 6 3 11.5 3.07 5.54 0 1 0.61 4 2 0 5 0 0 2 2 0 17389 0.62 0.53 15 0.77 2477.4 130.0 28.7
0 0 1 1 2 2 4.6 3.66 4.82 1 2 0.55 19 3 3 5 0 1 1 2 1 6756 0.15 0.5 9 0.75 6827.5 95.0 33.2
1 0 1 3 3 2 7.7 1.91 5.83 1 0 0.18 18 2 1 0 0 2 1 0 2 45975 0.36 0.85 1 0.22 945.6 50.4 44.9
0 0 0 2 1 3 4.0 5.96 3.19 1 0 0.67 12 3 5 6 1 0 2 1 2 20724 0.81 0.65 2 0.66 13133.3 26.3 41.6
0 0 2 1 2 0 5.4 7.86 4.24 2 0 0.63 3 3 2 8 1 1 0 0 2 36568 0.26 0.33 6 0.2 17552.8 39.1 51.0
;
run;

/* randomly select 60% of the data for training and 40% for validation*/
data target.training target.validation;
set target.credit;
RND = ranuni(20041206);
if (RND <= .60) then output target.training;
else output target.validation;
run;

/*stepwise method for variable selection based on logistic regression*/
title 'Stepwise method for variable selection based on logistic regression ';
proc logistic data=target.training outest=betas covout;
   model target (event='1')= 	BanruptcyInd CollectCnt DerogCnt InqCnt06 InqFinanceCnt24 InqTimeLast
   TL50UtilCnt TL75UtilCnt TLBadCnt24 TLBadDerogCnt TLBalHCPct TLCnt TLCnt03
   TLCnt12 TLCnt24 TLDel3060Cnt24 TLDel60Cnt TLDel60Cnt24 TLDel60CntAll
   TLDel90Cnt24 TLMaxSum TLOpen24Pct TLOpenPct TLSatCnt TLSatPct TLSum  TLTimeFirst TLTimeLast
                / selection=stepwise
                  slentry=0.3
                  slstay=0.35
                  details
                  lackfit;
   output out=pred p=phat lower=lcl upper=ucl;
   ods output Association=Association;
run;

proc print data=target.training;
run;
proc print data=target.validation;
run;
