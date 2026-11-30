/* stand-in setup: the formats and a small dataset shaped like the merged NHANES "Project" data */
/* formats Elevated_LDLf, Smoking_Levelf and RIAGENDRf, defined up front so the data step can use them */
proc format;
value  Elevated_LDLf 0 = "Not Elevated LDL Level"
                     1 = "Elevated LDL Level";
value Smoking_Levelf 0 = "Light Smoker"
                     1 = "Moderate Smoker"
                     2 = "Heavy Smoker";
value    RIAGENDRf   1 = "Male"
                     2 = "Female";
run;

/* small stand-in for the merged NHANES dataset "Project" (same columns as the merge step produces) */
data Project;
input SEQN RIDAGEYR RIAGENDR SMD650 LBDLDL BMXBMI;
datalines;
93701 66 2 20 122 29.7
93702 31 1 20 84 30.7
93703 70 1 10 104 32.0
93704 54 1 777 75 26.1
93705 26 2 20 40 22.6
93706 25 2 12 94 33.7
93707 78 1 2 62 23.5
93708 73 2 25 96 24.6
93709 33 1 15 85 26.0
93710 33 1 3 104 39.2
93711 55 1 999 145 28.4
93712 62 1 3 123 23.5
93713 74 2 2 53 28.5
93714 42 1 20 116 35.1
93715 41 2 1 125 46.6
93716 66 2 40 106 21.7
93717 75 2 25 127 27.4
93718 42 1 20 71 40.6
93719 21 2 5 93 32.9
93720 45 2 10 108 42.1
93721 18 2 20 52 31.5
93722 54 1 20 113 29.9
93723 73 1 1 90 20.3
93724 24 1 25 116 32.0
93725 30 1 19 102 23.9
93726 64 2 5 150 13.6
93727 75 1 2 102 25.3
93728 49 2 2 93 27.0
93729 27 2 40 69 18.9
93730 79 2 2 182 32.8
93731 57 2 19 . 27.7
93732 23 1 2 85 28.5
93733 35 2 10 79 23.3
93734 78 2 3 93 36.2
93735 22 1 8 78 16.4
93736 44 1 40 112 27.1
93737 43 2 30 129 24.9
93738 57 2 1 111 29.8
93739 70 2 12 92 24.1
93740 33 1 1 78 24.6
93741 34 2 18 133 .
93742 49 2 20 141 27.3
93743 45 1 20 167 29.7
93744 36 2 30 132 33.8
93745 35 2 40 95 27.1
93746 61 1 15 100 32.9
93747 32 2 3 87 45.2
93748 56 1 3 135 26.6
93749 68 1 20 94 19.1
93750 21 2 20 93 22.3
93751 85 1 30 45 31.3
93752 57 1 3 61 16.6
93753 51 1 2 124 26.3
93754 33 1 8 170 24.8
93755 66 1 2 82 33.2
93756 53 1 40 114 31.2
93757 21 1 8 90 29.9
93758 21 2 20 138 17.7
93759 64 1 20 117 29.7
93760 48 2 3 48 26.9
93761 35 2 20 84 23.7
93762 28 1 3 102 35.2
93763 54 2 25 161 18.7
93764 59 2 2 67 43.2
93765 73 1 20 55 34.0
93766 22 2 12 105 31.3
93767 32 2 20 115 26.9
93768 70 2 3 80 28.9
93769 37 2 15 74 25.3
93770 29 1 30 147 18.8
;
run;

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

title1 'Smoking Level vs. Elevated LDL Level';
title2 'Crude Model';
proc logistic data = Project; 
class Smoking_Level (ref = "Light Smoker") / param = ref; 
class Elevated_LDL (ref = "Not Elevated LDL Level") / param = ref; 
model Elevated_LDL = Smoking_Level; 
run; 

title1 'Smoking Level vs. Elevated LDL Level';
title2 'Adjusted Model';
proc logistic data = Project; 
class Smoking_Level (ref = "Light Smoker") / param = ref; 
class Elevated_LDL (ref = "Not Elevated LDL Level") / param = ref; 
class RIAGENDR (ref = "Male") / param = ref; 
model Elevated_LDL = Smoking_Level RIDAGEYR RIAGENDR BMXBMI;  
run; 
