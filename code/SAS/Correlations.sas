/*********************************************************************************************************************
TITLE: EPIGENETIC EXPOSURE SIGNATURES - exposures x MRS - PEER REVIEW SCRIPT
DATE STARTED: 07/16/2026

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

%let envsigs = CombP1E5__Lindane CombF01__Metolachlor CombP1E5__Metolachlor CombP1E5__A_2_4_D CombGW__Picloram 
CombF005__HEPTACHLOR CombF005__MESOTRIONE CombF01__MESOTRIONE CombP1E5__ATRAZINE CombP1E5__pm2_510 CombP1E5__pm2_5 CombGW__NO2;

%let lifesigs= CombGW__MDS CombGW__AHEI CombP1E5__AHEI CombGW__smoking CombGW__smoking_sm13 ; 

%let metsigs = CombGW__BMI CombF005__obesity; 


%let envex = ADI2015_RANK meii_value heavyprec heatw coldw tri pm25 ozone uv noise greenaopens radcont agricultural_pesticides total_high_kg;

%let BMI = BMI_current bmi_PREDX;

%let lifestyle = acs_diet dietscore diet_fruit diet_veg diet_fastfood diet_procmeat diet_redmeat diet_soda smoke_sts Smoke_ecigever;



/*********************
2. Correlation
*********************/
Title "MRS x exposures";

*2.1 MRS x environmental exposures;
Title2 "environmental signatures & exposures";
proc corr data=mrs spearman;
var &envsigs &envex;
run;
title2;

*2.2 MRS x lifestyle;
Title2 "lifestyle signatures & exposures";
proc corr data=mrs spearman;
var &lifesigs &lifestyle;
run;
title2;

*2.3 MRS x metabolic;
Title2 "metabolic signatures & exposures";
proc corr data=mrs spearman;
var &metsigs &BMI;
run;
title2;
title;

*means of MRS by categorical exposure;
Title "Signature means by categorical exposures";

title2 "Smoking";
proc means data=mrs;
format smoke_sts smoke_sts.;
class smoke_sts;
var &lifesigs;
run;

title2 "E-cig";
proc means data=mrs;
class smoke_ecigever;
var &lifesigs;
run;

title2 "ACS diet";
proc means data=mrs;
class acs_diet;
var &lifesigs;
run;


title2 "Vegetables";
proc means data=mrs;
class diet_veg;
var &lifesigs;
run;

title2 "fruit";
proc means data=mrs;
class diet_fruit;
var &lifesigs;
run;

title2 "BMI";
proc means data=mrs;
class BMI_group;
var &metsigs;
run;



/***** exporting for R heatmap ****/
data r; set mrs; 
format diet_fruit diet_veg diet_fastfood diet_procmeat diet_redmeat diet_soda;
keep  &envsigs &envex &lifesigs &lifestyle &metsigs &BMI;
run; 

proc export data=r 
outfile=/*"OUTFILE LOCATION.csv"*/
    dbms=csv
    replace;
run;



