data Project; set Project;
keep RIDAGEYR RIAGENDR SMD650 LBDLDL BMXBMI SEQN;
if RIAGENDR = . then delete; 
if RIDAGEYR < 21 or RIDAGEYR > 79 then delete; 
if LBDLDL = . then delete; 
if SMD650 in (777 999 .) then delete;
if BMXBMI = . then delete; 
run;

data Project; set Project; 
if LBDLDL < 100 then Elevated_LDL = 0;
if LBDLDL >= 100 then Elevated_LDL = 1; 
if SMD650 <= 10 then Smoking_Level = 0; 
if 11 <= SMD650 <= 19 then Smoking_Level = 1; 
if SMD650 >= 20 then Smoking_Level = 2; 
format Elevated_LDL Elevated_LDLf. Smoking_Level Smoking_Levelf. RIAGENDR RIAGENDRf.; 
run; 

proc univariate data = Project plots; 
var LBDLDL; 
histogram LBDLDL/normal; 
run; 
