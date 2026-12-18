********************************************************************************************************;
**  Program Name: /home/jhull/nangrong/prog_sas/p03_gom/p03_00_a.sas
**  Programmer: james r. hull
**  Start Date: 2011 February 21
**  Purpose:
**   1.) Create a dataset that is properly formatted for GoM modeling
**
**  Input Data:
**   '/home/jhull/nangrong/data_sas/2000/current/hh00.xpt'
**   '/home/jhull/nangrong/data_sas/2000/current/indiv00.xpt'
**   '/home/jhull/nangrong/data_sas/2000/current/comm00.xpt'
**   '/home/jhull/nangrong/data_sas/2000/current/plots00.xpt'
**  Output Data:
**   '/home/jhull/nangrong/data_sas/p03_gom/current/p03_00_a.xpt'
**
**  Notes:
**   1.) This file creates all of the variables with prefix "a"
********************************************************************************************************;

*******************************************
**  Options and General Macro Variables  **
*******************************************;

options nocenter linesize=80 pagesize=60;

%let y=00; 

/* sample-data setup: the original reads .xpt transport files from the author's machine;
   here the same librefs point at the current folder and small stand-in tables are built below */
libname in&y.01 ".";
libname in&y.02 ".";
libname in&y.06 ".";


data in&y.01.indiv00;
     length hhid00 $4 cep00 $2 x17 x18 $4;
     input hhid00 $ cep00 $ x1 x3 x4 x13 x17 $ x18 $ x20 code2;
     datalines;
0001 01 1 40 1 1 ..   ..   6  0
0001 02 1 38 2 2 ..   ..   4  0
0001 03 1 10 1 3 1_01 1_02 0  0
0001 04 1 7  2 3 1_01 1_02 0  0
0002 01 1 55 2 1 ..   ..   95 0
0002 02 1 30 1 3 ..   1_01 8  0
0002 03 1 6  1 4 ..   1_01 0  0
0003 01 1 62 1 1 ..   ..   97 0
0003 02 2 12 2 3 1_01 ..   3  0
0004 01 1 29 2 1 ..   ..   12 0
0004 02 1 3  1 3 ..   1_01 0  0
;
run;

data in&y.06.hh00v84;
     length hhid00 $4;
     input hhid00 $;
     datalines;
0001
0002
0003
0004
0005
;
run;

********************************************************************************************************;
** a01: education of hh head **;

%let f=a01;  ** update with each new variable **;

data w&f.01 (keep=hhid00 n&f c&f);
     set in&y.01.indiv00 (keep=hhid00 x13 x20);
     if x20 in (0:20) then n&f.ed=x20;
	 else if x20 in (94,95) then n&f.ed=1;
        else if x20 in (97) then n&f.ed=4;
             else n&f.ed=.;                          
     if x13 in (1:18) then n&f.rl=x13;
       else n&f.rl=.;
     if n&f.rl in (1) then do;
                              n&f=n&f.ed;
                              if n&f.ed in (0:4) then c&f=0;
                                 else if n&f.ed in (5:6) then c&f=1;
                                 else if n&f.ed in (7:20) then c&f=2;
                                 else c&f=.;
                           end;
     if n&f.rl=1;
run;

proc sort data=w&f.01 out=w&f.02a;
     by hhid00;
run;

proc sort data=in&y.06.hh00v84 (keep=hhid00) out=w&f.02b;
     by hhid00;
run;


data w&f.03;
     merge w&f.02a (in=a)
           w&f.02b (in=b);
     by hhid00;
     if b=1;
run;

data w&f.final;
     set w&f.03;
     label n&f="num: educational attainment of hh head"
           c&f="ord: educational attainment of hh head";
run;

** Coding for Categorical Variable: 0=hh head education 0-4 years
                                    1=hh head education 5-6 years    
                                    2=hh head education 7+ years   **;


********************************************************************************************************;
** a02: sex of hh head is female **;

%let f=a02;  ** update with each new variable **;

data w&f.01 (keep=hhid00 n&f c&f);
     set in&y.01.indiv00 (keep=hhid00 x4 x13);
     if x4 in (1) then n&f=0;
        else if x4 in (2) then n&f=1;
        else n&f=.;
     if x13 in (1:18) then n&f.rl=x13;
       else n&f.rl=.;     
     if n&f.rl in (1) then do;
                            c&f=n&f;
                           end;
     if n&f.rl=1;
run;

proc sort data=w&f.01 out=w&f.02a;
     by hhid00;
run;

proc sort data=in&y.06.hh00v84 (keep=hhid00) out=w&f.02b;
     by hhid00;
run;


data w&f.03;
     merge w&f.02a (in=a)
           w&f.02b (in=b);
     by hhid00;
     if b=1;
run;

data w&f.final;
     set w&f.03;
     label n&f="num: sex of hh head is female"
           c&f="cat: sex of hh head is female";
run;

** Coding for Categorical Variable: 0=sex of hh head is not female
                                    1=sex of hh head is female      **;

********************************************************************************************************;
