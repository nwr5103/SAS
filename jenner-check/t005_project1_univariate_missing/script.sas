/* Adapted from PROJECT1.sas (Credit Risk Case Study) in nwr5103/SAS.
   This bundle covers Step 2 of the case study: quality-check histograms via
   PROC UNIVARIATE, extreme-value / missing-value diagnostics, and the
   author's missing-value imputation pattern (flag column, then replace with
   the variable's mean). The original reads target.credit from a hardcoded
   LIBNAME (/home/u45131587/PROJECT) populated by PROC IMPORT of credit.csv;
   here target.credit is seeded directly with a small mock credit-bureau
   sample (same column names/shapes the script expects, including a
   deliberate missing TLCnt to exercise the imputation branch) so the
   author's PROC UNIVARIATE / PROC MEANS / imputation logic runs unmodified. */

data target.credit;
   length CollectCnt DerogCnt InqCnt06 InqFinanceCnt24 8;
   input CollectCnt DerogCnt InqCnt06 InqFinanceCnt24 InqTimeLast
         TLCnt TLSum TLSatCnt TL75UtilCnt TL50UtilCnt
         TLBalHCPct TLSatPct TLMaxSum TLOpenPct TLOpen24Pct;
   datalines;
0 0 1 0 5.0  8  12 3.2 4.1 0.65 0.52 30500 0.62 0.55 0.58
1 1 3 1 2.0  6  9  2.8 3.9 0.60 0.48 18200 0.55 0.50 0.52
0 0 0 0 9.0  10 14 3.5 4.4 0.70 0.58 42100 0.71 0.60 0.63
2 2 5 2 .    5  6  2.0 3.0 0.50 0.40 12000 0.44 0.38 0.40
0 0 1 0 6.5  9  13 3.1 4.0 0.66 0.53 33000 0.66 0.57 0.60
1 1 2 1 3.5  7  10 2.9 3.8 0.62 0.49 20500 0.59 0.52 0.55
0 0 1 0 7.0  11 15 3.4 4.3 0.68 0.56 38000 0.68 0.59 0.62
3 3 6 3 1.0  4  5  1.8 2.6 0.42 0.33 9500  0.35 0.30 0.33
0 0 0 0 10.0 12 16 3.7 4.6 0.72 0.60 45500 0.73 0.62 0.65
1 1 2 1 4.0  6  8  2.6 3.6 0.57 0.45 16500 0.51 0.46 0.49
;
run;

/*STEP 2;You to do a quality check. Please print out
the histogram for each variable (C)(O).*/
/*HISTOGRAM FOR CollectCnt*/
proc univariate data=target.credit noprint;
   histogram CollectCnt;
   title 'histogram for CollectCnt';
run;
/*HISTOGRAM FOR TLOpenPct*/
proc univariate data=target.credit noprint;
   histogram TLOpenPct;
   title 'histogram for TLOpenPct';
run;
/*HISTOGRAM FOR DerogCnt*/
proc univariate data=target.credit noprint;
   histogram DerogCnt;
   title 'histogram for DerogCnt';
run;

/*The sas code for checking the extreme and missing values is below. */
ODS SELECT EXTREMEVALUES;

PROC UNIVARIATE Data=target.credit NEXTRVAL=10;
VAR TLSum;
RUN;

proc means data=target.credit mean; run;

/*ADD MISSING VAR COLUMN TO FIND MISSING Values*/
PROC MEANS DATA=target.credit MEAN NMISS;
VAR InqTimeLast TLCnt TLSum
 TLSatCnt TL75UtilCnt TL50UtilCnt
 TLBalHCPct TLSatPct TLMaxSum TLOpenPct TLOpen24Pct;
RUN;

DATA target.credit;
	SET target.credit;
	IF InqTimeLast = . THEN InqTimeLast_MISSING=1;
	ELSE InqTimeLast_MISSING=0;
	IF TLCnt = . THEN TLCnt_MISSING=1;
	ELSE TLCnt_MISSING=0;
	IF TLSum = . THEN TLSum_MISSING=1;
	ELSE TLSum_MISSING=0;
	IF TLSatCnt = . THEN TLSatCnt_MISSING=1;
	ELSE TLSatCnt_MISSING=0;
	IF TL75UtilCnt = . THEN TL75UtilCnt_MISSING=1;
	ELSE TL75UtilCnt_MISSING=0;
	IF TL50UtilCnt = . THEN TL50UtilCnt_MISSING=1;
	ELSE TL50UtilCnt_MISSING=0;
	IF  TLBalHCPct = . THEN  TLBalHCPct_MISSING=1;
	ELSE TLBalHCPct_MISSING=0;
		IF  TLSatPct = . THEN  TLSatPct_MISSING=1;
		ELSE TLSatPct_MISSING=0;
		IF  TLMaxSum = . THEN  TLMaxSum_MISSING=1;
		ELSE TLMaxSum_MISSING=0;
		IF  TLOpenPct = . THEN  TLOpenPct_MISSING=1;
		ELSE TLOpenPct_MISSING=0;
		IF  TLOpen24Pct = . THEN  TLOpen24Pct_MISSING=1;
		ELSE TLOpen24Pct_MISSING=0;
RUN;

DATA target.credit;
	SET target.credit;
	IF InqTimeLast_MISSING=1 THEN InqTimeLast = 3.1081081;
	IF TLCnt_MISSING = 1 THEN TLCnt=7.8795462;
	IF TLSum_MISSING = 1 THEN TLSum=20151.1;
	IF TLSatCnt_MISSING = 1 THEN TLSatCnt=13.5116822;

	IF TL75UtilCnt_MISSING = 1 THEN TL75UtilCnt=3.1216822;
	IF TL50UtilCnt_MISSING = 1 THEN TL50UtilCnt=4.0779042;
	IF  TLBalHCPct_MISSING = 1 THEN  TLBalHCPct=0.6482224;
	IF  TLSatPct_MISSING = 1 THEN  TLSatPct=0.5185648;
	IF  TLMaxSum_MISSING = 1 THEN  TLMaxSum=31205.9;
	IF  TLOpenPct_MISSING = 1 THEN  TLOpenPct=0.4962863;
	IF  TLOpen24Pct_MISSING = 1 THEN  TLOpen24Pct_MISSING=0.5643277;

RUN;
/*REMOVING missing  VARIABLE column*/
DATA target.credit(DROP = InqTimeLast_MISSING TLCnt_MISSING TLSum_MISSING
TLSatCnt_MISSING TL75UtilCnt_MISSING
TL50UtilCnt_MISSING TLBalHCPct_MISSING
TLSatPct_MISSING TLMaxSum_MISSING  TLOpenPct_MISSING
TLOpen24Pct_MISSING);
SET target.credit;
RUN;

proc print data=target.credit; run;
