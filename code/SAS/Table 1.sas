/*********************************************************************************************************************
TITLE: EPIGENETIC EXPOSURE SIGNATURES - TABLE 1 - PEER REVIEW SCRIPT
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

%let cat = sex race state incgrp bmi seerstage site_group smoke_sts;
%let cont = ADI2015_RANK meii dietscore;

%let sigs = CombGW__MDS CombGW__AHEI CombGW__smoking CombGW__BMI CombF005__obesity CombP1E5__Lindane 
CombF01__Metolachlor CombP1E5__Metolachlor CombP1E5__A_2_4_D CombGW__Picloram CombP1E5__pm2_510
CombP1E5__AHEI CombGW__smoking_sm13 CombF005__HEPTACHLOR CombF005__MESOTRIONE CombF01__MESOTRIONE CombP1E5__ATRAZINE CombGW__NO2 CombP1E5__pm2_5; 


/***************************
2. TABLE 1
***************************/
%macro t1;
%do i=1 %to %sysfunc(countw(&cat, ' '));
ods output crosstabfreqs = t1cat_%scan(&cat,&i);
	proc freq data=mrs;
		table %scan(&cat,&i)*agecat/chisq;
	run;

*format freq output for merge;
data t1cat_%scan(&cat,&i); set t1cat_%scan(&cat,&i);
freq = strip(put(Frequency, 8.)) || " (" || strip(put(ColPercent, 8.1))||"%)";
run;

data t1cat_%scan(&cat,&i); set t1cat_%scan(&cat,&i);
length characteristic $50 category $50;
characteristic="%scan(&cat,&i)";
category=%scan(&cat,&i);
put category;
drop _TYPE_ TABLE  colpercent;
run;

*merge;
proc sort data= t1cat_%scan(&cat,&i);
by characteristic category;
run;

data cat_merge;
set t1cat_:;
run;

%end;
%mend;
%t1;

*use above merged table to create table by age group;
data eo_cat; set cat_merge;
if agecat = 1 then EOCRC = freq;
	else delete;
if category ='' then delete; 
keep characteristic category eocrc;
run; 

data io_cat; set cat_merge;
if agecat = 2 then IOCRC = freq;
	else delete;
if category ='' then delete; 
keep characteristic category iocrc;
run; 

data lo_cat; set cat_merge;
if agecat = 3 then LOCRC = freq;
	else delete;
if category ='' then delete; 
keep characteristic category locrc;
run; 


*continuous vars;
%macro t1con;
%do i=1 %to %sysfunc(countw(&cont, ' '));
proc means data=mrs nway noprint; 
	class agecat;
	var %scan(&cont,&i); 
	output out=t1cont_%scan(&cont,&i)
	mean = mean_%scan(&cont,&i)
	std = std_%scan(&cont,&i);
run;

data t1cont_%scan(&cont,&i); set t1cont_%scan(&cont,&i); 
length characteristic $50 ;
characteristic="%scan(&cont,&i)";
m_sd = strip(put(mean_%scan(&cont,&i), 8.2)) || " (" || strip(put(sd_%scan(&cont,&i), 8.1))||")";
run;

data cont_merge; 
set t1cont_:;
run;

%end;
%mend;
%t1con;

proc anova data=mrs ; 
class agecat;
	model dietscore = agecat; 
	means agecat;
run;


*use above merged table to create table by age group;
data eo_cont; set cont_merge;
if agecat = 1 then EOCRC = m_sd;
	else delete;
category = "";
keep characteristic category eocrc;
run; 

data io_cont; set cont_merge;
if agecat = 2 then IOCRC = m_sd;
	else delete;
category = "";
keep characteristic category iocrc;
run; 

data lo_cont; set cont_merge;
if agecat = 3 then LOCRC = m_sd;
	else delete;
category = "";
keep characteristic category locrc;
run; 


*merging categorical and continuous descrptive tables;
proc sort data = eo_cat; by characteristic category; run;
proc sort data = io_cat; by characteristic category; run;
proc sort data = lo_cat; by characteristic category; run;
proc sort data = eo_cont; by characteristic category; run;
proc sort data = io_cont; by characteristic category; run;
proc sort data = lo_cont; by characteristic category; run;

data T1full; 
merge eo_: io_: lo_:;
by characteristic category;
run;

title "Table 1" ; proc print noobs data=t1full; run; title;


/*ANOVA test of MRS by age onset category*/
%macro sigs;
%do i=1 %to %sysfunc(countw(&sigs, ' '));
proc anova data=mrs;
class agecat;
model %scan(&sigs,&i) = agecat; 
means agecat;
run;
%end;
%mend;
%sigs;

/***** exporting for R means figure****/
data r; set mrs; 
keep agecat &sigs;
run; 

proc export data=r 
outfile=/*"OUTFILE LOCATION.csv"*/
    dbms=csv
    replace;
run;
