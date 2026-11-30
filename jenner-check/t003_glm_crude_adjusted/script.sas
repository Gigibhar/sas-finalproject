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

title1 'Smoking Level vs. LDL Cholesterol Level';
title2 'Crude Model';
proc glm data = Project; 
class Smoking_Level (ref = 'Light Smoker');
model LBDLDL = Smoking_Level/ solution clparm; 
run;

title1 'Smoking Level vs. LDL Cholesterol Level';
title2 'Adjusted Model';
proc glm data = Project; 
class Smoking_Level (ref = 'Light Smoker');
class RIAGENDR (ref = 'Male');
model LBDLDL = Smoking_Level RIDAGEYR RIAGENDR BMXBMI/ solution clparm; 
run;
