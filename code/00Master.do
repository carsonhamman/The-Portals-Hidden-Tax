// 00_master.do — rebuild the whole project in order
clear all

// Project folder = the folder that contains code/, raw/, clean/ and output/.
// Open Stata in that folder (or in code/) before running this file,
// or replace the two lines below with:  global root "/your/path/to/wbb"
if regexm("`c(pwd)'", "[/\\]code$") cd ..
global root "`c(pwd)'"
cd "$root"
// Create output folders if they don't exist yet
capture mkdir clean
capture mkdir output 
do "code/01import.do"
do "code/02winper.do"
do "code/02BConfrence.do"
do "code/03totalspending.do"
do "code/03btransfers.do"
do "code/04crosswalk.do"
do "code/05merge.do"
do "code/08transfers.do"
do "code/09charts.do"
