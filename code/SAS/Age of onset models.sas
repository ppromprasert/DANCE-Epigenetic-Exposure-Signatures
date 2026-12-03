/*********************************************************************************************************************
TITLE: EPIGENETIC EXPOSURE SIGNATURES - MRS & AGE ONSET MODELS - PEER REVIEW SCRIPT
DATE STARTED: 07/15/2026

*********************************************************************************************************************/

/********************************
1. Call  data 
*********************************/
*home; %let user= /*NAME*/;
libname dance /*"DATA FILE"*/;
options fmtsearch=(dance.formats);

data mrs; set dance.mrs; 
proc contents = mrs; 


%let sigs = CombGW__MDS CombGW__AHEI CombGW__smoking CombGW__BMI CombF005__obesity 
    CombP1E5__Lindane CombF01__Metolachlor CombP1E5__Metolachlor CombP1E5__A_2_4_D CombGW__Picloram CombP1E5__pm2_510; 

%let sigs2 = CombGW__MDS CombGW__AHEI CombGW__smoking CombGW__BMI CombF005__obesity CombP1E5__Lindane 
CombF01__Metolachlor CombP1E5__Metolachlor CombP1E5__A_2_4_D CombGW__Picloram CombP1E5__pm2_510
CombP1E5__AHEI CombGW__smoking_sm13 CombF005__HEPTACHLOR CombF005__MESOTRIONE CombF01__MESOTRIONE CombP1E5__ATRAZINE CombGW__NO2 CombP1E5__pm2_5; 


%let allmrs = CombF001__BMI CombF001__MESOTRIONE CombF001__Obesity CombF001__PCB CombF001__smoking CombF005__ACETOCHLOR
CombF005__BMI CombF005__HEPTACHLOR CombF005__MESOTRIONE CombF005__Obesity CombF005__PCB CombF005__PICLORAM CombF005__smoking
CombF01__ACETOCHLOR CombF01__HEPTACHLOR CombF01__MALATHION CombF01__MESOTRIONE CombF01__METOLACHLOR CombF01__PICLORAM CombF01__smoking
CombGW__ACETOCHLOR CombGW__AHEI CombGW__Alcohol CombGW__BMI CombGW__MDS CombGW__MESOTRIONE CombGW__NO2 CombGW__Obesity CombGW__PCB 
CombGW__PICLORAM CombGW__coffee CombGW__dicamba CombGW__education CombGW__smoking CombGW__smoking_sm13 CombP1E5__ACETOCHLOR CombP1E5__AHEI 
CombP1E5__ATRAZINE CombP1E5__A_2_4_D CombP1E5__Alcohol CombP1E5__BMI CombP1E5__CHLORDANE CombP1E5__GLYPHOSATE CombP1E5__HEPTACHLOR 
CombP1E5__LINDANE CombP1E5__MALATHION CombP1E5__MDS CombP1E5__MESOTRIONE CombP1E5__METOLACHLOR CombP1E5__NO2 CombP1E5__Obesity CombP1E5__PCB 
CombP1E5__PICLORAM CombP1E5__TOXAPHENE CombP1E5__birthweight CombP1E5__cannabis CombP1E5__dicamba CombP1E5__pm2_5 CombP1E5__pm2_510 CombP1E5__smoking;

/*prepping data for models*/
*standardizing MRS;
proc stdize data=mrs out=mrs method=std OPREFIX SPREFIX=Std;
   var Comb:;
run;


*binary MEEI for strata;
proc univariate data=mrs; 
var meii_value;
run;

data mrs; set mrs; 
if meii_value = . then meei_bi = "";
else if meii_value <=2 then meei_bi = "Low"; /*creating binary MEEI variable cut at median*/
else if meii_value >2 then meei_bi = "Hih";
run;


/***************************
2. LINEAR REGRESSION
per SD-MRS --> onset age
***************************/
Title "Linear regression: MRS to onset";

* 2.1 Crude models;
title2 "Crude - a priori";
%macro crudesig;
%do i=1 %to %sysfunc(countw(&sigs2, ' ')); 
proc reg data=mrs; 
model age_at_diagnosis = Std%scan(&sigs2, &i) / stb clb;
run;
%end;
%mend; 
%crudesig; 
title2;


*2.2 Sex adjusted models;
title2 "Sex adjusted - a priori";
%macro sexlin;
%do i=1 %to %sysfunc(countw(&sigs2, ' ')); 
proc glm data=mrs plots=none; 
class sex;
model age_at_diagnosis = Std%scan(&sigs2, &i) sex / solution clparm;
ods select parameterestimates;
run;
quit;
%end;
%mend; 
%sexlin; 
title2;

*2.3 Race adjusted models; 
title2 "Race adjusted - a priori";
%macro racelin;
%do i=1 %to %sysfunc(countw(&sigs2, ' ')); 
proc glm data=mrs plots=none; 
class race;
model age_at_diagnosis = Std%scan(&sigs2, &i) race / solution clparm;
ods select parameterestimates;
run;
quit;
%end;
%mend; 
%racelin; 
title2;

*2.3 ADI adjusted models; 
title2 "ADI adjusted - a priori";
%macro adilin;
%do i=1 %to %sysfunc(countw(&sigs2, ' ')); 
proc glm data=mrs plots=none; 
model age_at_diagnosis = Std%scan(&sigs2, &i) ADI2015_RANK / solution clparm;
ods select parameterestimates;
run;
quit;
%end;
%mend; 
%adilin; 
title2;
title;

*2.4 using full MRS list in crude model for explore - no adjustments; 
Title "Linear regression: MRS to onset";
title2 "Crude - full MRS list";
%macro crudefull;
%do i=1 %to %sysfunc(countw(&allmrs, ' ')); 
proc reg data=mrs plots=none; 
model age_at_diagnosis = Std%scan(&allmrs, &i) / stb clb;
run;
quit;
%end;
%mend; 
%crudefull; 
title2;
title;


/********************************
3. POLYTOMOUS REGRESSION
per SD-MRS --> EO, IO, LO (ref)
*********************************/
Title "Polytomous regression: MRS to age onset category";

* 2.1 Crude models;
title2 "Crude - a priori & linear regression identified signatures";
%macro crudepoly;
%do i=1 %to %sysfunc(countw(&sigs2, ' ')); 
proc logistic data=mrs;
class agecat (ref='65+')/param=ref;
model agecat = Std%scan(&sigs2, &i) / link=glogit;
run;
quit;
%end;
%mend; 
%crudepoly; 
title2;

* 2.1 Sex-adjusted models;
title2 "Sex adjusted - a priori & linear regression identified signatures";
%macro sexpoly;
%do i=1 %to %sysfunc(countw(&sigs2, ' ')); 
proc logistic data=mrs; 
class agecat (ref='65+') sex/param=ref;
model agecat = Std%scan(&sigs2, &i) sex/ link=glogit;
run;
quit;
%end;
%mend; 
%sexpoly; 
title2;

* 2.1 Race-adjusted models;
title2 "Race adjusted - a priori & linear regression identified signatures";
%macro racepoly;
%do i=1 %to %sysfunc(countw(&sigs2, ' ')); 
proc logistic data=mrs; 
class agecat (ref='65+') race/param=ref;
model agecat = Std%scan(&sigs2, &i) race/ link=glogit;
run;
quit;
%end;
%mend; 
%racepoly; 
title2;
title;


* 2.1 ADI-adjusted models;
title2 "ADI adjusted - a priori & linear regression identified signatures";
%macro adipoly;
%do i=1 %to %sysfunc(countw(&sigs2, ' ')); 
proc logistic data=mrs; 
class agecat (ref='65+') /param=ref;
model agecat = Std%scan(&sigs2, &i) ADI2015_RANK/ link=glogit;
run;
quit;
%end;
%mend; 
%adipoly; 
title2;
title;




/*********************************
4. STRATIFIED & INTERACTED MODELS
per SD-MRS --> onset age
*********************************/
* 2.1 Stratied by [macro];
*use macro below to update stratifying var:
	sex, race, state, ADI, MEEI;
Title "Stratified linear models: MRS to onset";
%let strat = race; *update stratifier; 
%macro strat;
proc sort data=mrs; by &strat; run; 
title2 "By &strat";
%do i=1 %to %sysfunc(countw(&sigs2, ' ')); 
proc reg data=mrs plots=none; 
model age_at_diagnosis = Std%scan(&sigs2, &i) / stb clb;
by &strat;
run;
title2;
%end;
%mend; 

%strat; *run macro;
