/* Adapted from PROJECT1.sas (Credit Risk Case Study) in nwr5103/SAS.
   The case study's final step: transform skewed count/dollar variables with
   LOG1PX (log(x+1), well-behaved at x=0) ahead of a second logistic fit, then
   drop the untransformed originals. Original reads target.credit from a
   hardcoded LIBNAME (/home/u45131587/PROJECT); here it's seeded directly via
   DATALINES with the same columns the transform step reads, including one
   zero-valued CollectCnt so LOG1PX's log(x+1) behavior at x=0 is exercised.
   The LOG1PX calls, variable names, and DROP list are otherwise unmodified. */

data target.credit;
   input CollectCnt DerogCnt InqCnt06 InqFinanceCnt24 InqTimeLast
         TL50UtilCnt TL75UtilCnt TLBadCnt24 TLBadDerogCnt TLBalHCPct TLCnt
         TLCnt03 TLCnt12 TLCnt24 TLDel3060Cnt24 TLDel60Cnt TLDel60Cnt24
         TLDel60CntAll TLDel90Cnt24 TLMaxSum TLOpen24Pct TLSatCnt TLSum TLTimeLast;
   datalines;
0 0 1 0 5.0  4.1 3.2 2 2 0.65 8  1 4 9 1 1 0 2 1 30500 0.55 12 21176.5 4.4
1 1 3 1 2.0  3.9 2.8 1 1 0.60 6  3 2 4 1 2 0 1 1 18200 0.50 9  20324.4 30.8
0 0 0 0 9.0  4.4 3.5 1 2 0.70 10 1 4 3 2 2 1 3 0 42100 0.63 11 23771.8 55.9
2 2 5 2 6.5  4.0 2.0 2 2 0.50 5  0 3 1 1 2 2 2 2 12000 0.40 14 5030.5  20.6
0 0 1 0 6.5  4.0 3.1 2 2 0.66 9  0 0 6 0 2 2 1 1 33000 0.60 2  1934.3  55.5
;
run;

/* using log1px -log(x+1) function to transform skewed variables*/
data target.logcredit;
   set target.credit ;
   logCollectCnt=log1px(CollectCnt);
   logDerogCnt=log1px(DerogCnt);
   logInqCnt06=log1px(InqCnt06);
   logInqFinanceCnt24=log1px(InqFinanceCnt24);
   logInqTimeLast=log1px(InqTimeLast);
   logTL50UtilCnt=log1px(TL50UtilCnt);
   logTL75UtilCnt=log1px(TL75UtilCnt);
   logTLBadCnt24=log1px(TLBadCnt24);
   logTLBadDerogCnt=log1px(TLBadDerogCnt);
   logTLBalHCPct=log1px(TLBalHCPct);
   logTLCnt=log1px(TLCnt);
    logTLCnt03=log1px(TLCnt03);
     logTLCnt12=log1px(TLCnt12);
      logTLCnt24=log1px(TLCnt24);
       logTLDel3060Cnt24=log1px(TLDel3060Cnt24);
  logTLDel60Cnt = log1px(TLDel60Cnt);
 logTLDel60Cnt24 = log1px(TLDel60Cnt24);
 logTLDel60CntAll = log1px(TLDel60CntAll);
 logTLDel90Cnt24 = log1px(TLDel90Cnt24);
 logTLMaxSum = log1px(TLMaxSum);
 logTLOpen24Pct = log1px(TLOpen24Pct);
 logTLSatCnt = log1px(TLSatCnt);
  logTLSum = log1px(TLSum);
  logTLTimeLast = log1px(TLTimeLast);
   run;

/*REMOVING missing  VARIABLE column*/
DATA target.logcredit(DROP = CollectCnt DerogCnt InqCnt06 InqFinanceCnt24 InqTimeLast
TL50UtilCnt TL75UtilCnt TLBadCnt24 TLBadDerogCnt TLBalHCPct TLCnt TLCnt03 TLCnt12
TLCnt24 TLDel3060Cnt24 TLDel60Cnt TLDel60Cnt24 TLDel60CntAll TLDel90Cnt24 TLMaxSum
TLOpen24Pct TLSatCnt TLTimeLast);
SET target.logcredit;
RUN;

proc print data=target.logcredit;
run;
