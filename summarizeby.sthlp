{smcl}
{* *! version 2.0.0  11dec2026}{...}
{vieweralsosee "[D] statsby" "help statsby"}{...}
{vieweralsosee "[R] summarize" "help summarize"}{...}
{vieweralsosee "" "--"}{...}
{vieweralsosee "xtmipolateu" "help xtmipolateu"}{...}
{viewerjumpto "Syntax" "summarizeby##syntax"}{...}
{viewerjumpto "Description" "summarizeby##description"}{...}
{viewerjumpto "Options" "summarizeby##options"}{...}
{viewerjumpto "Methods" "summarizeby##methods"}{...}
{viewerjumpto "Examples" "summarizeby##examples"}{...}
{viewerjumpto "Stored results" "summarizeby##results"}{...}
{viewerjumpto "Warnings and troubleshooting" "summarizeby##warnings"}{...}
{viewerjumpto "Limitations" "summarizeby##limitations"}{...}
{viewerjumpto "What's new" "summarizeby##whatsnew"}{...}

{title:Title}

{phang}
{cmd:summarizeby} {hline 2} {helpb statsby} with {helpb summarize} for every
variable, without a colon command

{title:Requirements}

{phang}
Stata 8 or later. No other packages are needed.

{marker syntax}{...}
{title:Syntax}

{p 8 17 2}
{cmd:summarizeby} [{it:exp_list}] {weight} {ifin} {cmd:,}
{c -(}{opt clear}|{opt sa:ving(filename[, replace])}{c )-}
[{it:options}]

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:Results}
{synopt:{opt clear}}replace the data in memory with the results{p_end}
{synopt:{opt sa:ving(filename)}}save the results to {it:filename}.dta (the
file is replaced) and keep the data in memory{p_end}

{syntab:Variables and groups}
{synopt:{opth var:list(varlist)}}summarize these variables; default: all
numeric variables{p_end}
{synopt:{opth by(varlist)}}groups of {cmd:statsby}; these variables are not
summarized themselves{p_end}

{syntab:summarize}
{synopt:{opt d:etail}}pass {opt detail} to {cmd:summarize}{p_end}
{synopt:{opt mean:only}}pass {opt meanonly} to {cmd:summarize}{p_end}
{synopt:{opt f:ormat}}pass {opt format} to {cmd:summarize}{p_end}

{syntab:statsby}
{synopt:{it:statsby_options}}other options of {helpb statsby}, e.g.
{opt total}, {opt subsets}, {opt missing}, {opt basepop()}{p_end}
{synoptline}
{p2colreset}{...}
{p 4 6 2}
{cmd:fweight}s, {cmd:aweight}s, {cmd:iweight}s and {cmd:pweight}s are
allowed (as in {helpb summarize}); see {help weight}.{p_end}

{marker description}{...}
{title:Description}

{pstd}
{cmd:summarizeby} runs

{p 12 12 2}
{cmd:statsby} {it:exp_list}{cmd:, by(}{it:groups}{cmd:):}
{cmd:summarize} {it:varname} {it:weight}{cmd:,} {it:options}

{pstd}
for every numeric variable of the data (or of {opt varlist()}) and collects
the results in one data set with one row per variable and group. The
variable {bf:variable} holds the name of the summarized variable; the other
variables are those of {it:exp_list} (by default all results of
{cmd:summarize}: {bf:N}, {bf:sum_w}, {bf:mean}, {bf:Var}, {bf:sd}, {bf:min},
{bf:max}, {bf:sum} and, with {opt detail}, the percentiles, skewness and
kurtosis) and the variables of {opt by()}.

{marker options}{...}
{title:Options}

{phang}
{opt clear} replaces the data in memory with the results.

{phang}
{opt saving(filename)} saves the results and keeps the data in memory. The
file is replaced if it exists; {cmd:saving(}{it:filename}{cmd:, replace)} is
accepted as well. One of {opt clear} and {opt saving()} is required.

{phang}
{opth varlist(varlist)} restricts the summarized variables. String variables
are skipped.

{phang}
{opth by(varlist)} is passed to {cmd:statsby}. The results are ordered by
variable and, within a variable, by group, in the order of {cmd:statsby}.

{phang}
{opt detail}, {opt meanonly} and {opt format} are passed to
{cmd:summarize}; the other options are passed to {cmd:statsby}.

{marker methods}{...}
{title:Methods}

{pstd}
The sample ({it:if} and {it:in}) is kept first, so {it:in} refers to the
observation numbers of the data set, not of the groups. Then
{cmd:statsby} is run for every variable, with the weight given to
{cmd:summarize}. The results are appended in the order of the variables.

{marker examples}{...}
{title:Examples}

        {cmd:. sysuse auto, clear}

{pstd}
All results of {cmd:summarize} for every variable:

        {cmd:. summarizeby, clear}

{pstd}
Selected statistics by group, saved to a file:

        {cmd:. sysuse auto, clear}
        {cmd:. summarizeby mean=r(mean) sd=r(sd), by(foreign) saving(stats)}

{pstd}
Weighted means of two variables:

        {cmd:. summarizeby mean=r(mean) [fw=rep78], clear varlist(price mpg)}

{pstd}
Medians with a total over the groups:

        {cmd:. sysuse auto, clear}
        {cmd:. summarizeby p50=r(p50), clear detail by(foreign) total}
        {cmd:. list in 1/3}
        * price: median 4782.5 (Domestic), 5759 (Foreign) and 5006.5 (total);
        * the total is the row with a missing value of foreign

{pstd}
Export the results to Excel:

        {cmd:. export excel using stats.xlsx, firstrow(variables) replace}

{marker results}{...}
{title:Stored results}

{pstd}
{cmd:summarizeby} stores no results; the results are the data set it
creates.

{marker warnings}{...}
{title:Warnings and troubleshooting}

{phang}
{c -} {it:specify either clear or saving()} and
{it:clear and saving() are mutually exclusive options} (r(198)): checked
before anything is computed.{p_end}
{phang}
{c -} {it:no numeric variables to summarize} (r(102)).{p_end}

{marker limitations}{...}
{title:Limitations}

{phang}
{c -} The statistics are those that {cmd:summarize} returns in {cmd:r()};
other statistics need {cmd:statsby} itself.{p_end}
{phang}
{c -} The variables are summarized one by one, so many variables and
groups take a while.{p_end}

{marker whatsnew}{...}
{title:What's new in version 2.0.0}

{p 8 10 2}
- weights are passed to {cmd:summarize} (version 1 gave r(111));{p_end}
{p 8 10 2}
- the variables of {opt by()} and of the weight are no longer summarized,
and string variables are skipped;{p_end}
{p 8 10 2}
- the results keep the order of the variables and of the groups (version 1
reversed the groups);{p_end}
{p 8 10 2}
- new option {opt varlist()}; {it:in} refers to the whole data set;{p_end}
{p 8 10 2}
- the options are checked before the work starts. Calls of version 1 work
as before.{p_end}

{title:Author}

{pstd}
{bf:Ilya Bolotov}
{break}Prague University of Economics and Business
{break}Prague, Czech Republic
{break}{browse "mailto:ilya.bolotov@vse.cz":ilya.bolotov@vse.cz}

{pstd}
Version 2.0.0 was prepared with the assistance of Claude (Anthropic), an AI
assistant.

{pstd}
    Thanks for citing this software and my works on the topic:

{p 8 8 2}
    Bolotov, I. (2020). SUMMARIZEBY: Stata module to use statsby
    functionality with summarize. Available from
    {browse "https://ideas.repec.org/c/boc/bocode/s458870.html"}.{p_end}
