/* Adapted from SASCRUNCH in nwr5103/SAS -- the "DATA Truncation" / LENGTH
   statement exercise, plus the preceding subsetting exercises it builds on
   (Profile -> Enrol). All literal DATALINES, no path or libname edits needed. */

/* Profile: character variables read via INPUT with $ (from the "Creating
   character variables II" section) */
Data Profile;
Input Pat_ID $ Enrol $ Bscore;
datalines;
P001 yes 99
P002 yes 101
p003 no 125
;
run;

/* Subsetting exercise: keep only patients enrolled in the study */
Data Enrol;
Set Profile;
if Enrol="yes";
run;

/* DATA Truncation exercise: without a LENGTH statement, character variables
   take their length from the first INPUT statement that defines them (here,
   8 bytes from Pat_ID $ above), silently truncating longer values below. */
Data Test;
    Input Name $ Gender $;
    Datalines;
    Christopher Male
    Elizabeth Female
    MacDonald Male
    ;
Run;

/* Fixed: a LENGTH statement ahead of INPUT widens Pat_ID to 10 bytes so the
   longer IDs below aren't truncated. */
Data Profile2;
Length Pat_ID $10;
Input Pat_ID $ Enrol $ Bscore;
datalines;
PAT3000001 yes 99
PAT3000002 yes 101
PAT3000003 no 125
;
run;

proc print data=Profile; run;
proc print data=Enrol; run;
proc print data=Test; run;
proc print data=Profile2; run;
