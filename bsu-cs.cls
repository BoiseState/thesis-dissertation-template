% bsu-cs.cls: Boise State University thesis, dissertation, and project class.
%
% Uses the classic look of the class by default, or the Graduate College Word
% template (docs/Boise State Dissertation and Thesis Template.dotm) with the
% wordtemplate option. Either way it builds a tagged, accessible PDF
% (PDF/UA-2). Compile with LuaLaTeX, and put a \DocumentMetadata
% line before \documentclass (see the template files).
%
% Class options:
%   thesis (default), dissertation, project  type of document
%   proposal                                  build a proposal instead
%   twoside (default), oneside                mirrored or fixed margins
%   classic (default), wordtemplate           Computer Modern and numbered
%                                             headings, or the Word template
% Any other option is an error, so a typo does not go unnoticed.

% chktex lints document text, so some of its warnings do not fit class code:
% 1 (command terminated with space) fires on every \ifcase list and length
% setting below, and 15 (unmatched begin) and 17 (brace count) are thrown
% off by the code environment, which opens a figure and verbatim that its
% catcode-changed helper closes.
% chktex-file 1
% chktex-file 15
% chktex-file 17

\NeedsTeXFormat{LaTeX2e}[2025/06/01]
\ProvidesClass{bsu-cs}[2026/12/06 v2026.12.06.3 Boise State thesis and dissertation class]

\RequirePackage{iftex}
\RequireLuaTeX

%% Options -------------------------------------------------------------------

\newcommand\bsu@doctype{thesis}
\newif\ifbsu@proposal
\newcommand\bsu@sides{twoside}
\newif\ifbsu@classic
\bsu@classictrue
\ExplSyntaxOn
\cs_new_protected:Npn \bsu@unknownoption
  {
    \ClassError { bsu-cs } { Unknown~option~`\l_keys_key_str' }
      { The~options~are~thesis,~dissertation,~project,~proposal,~twoside,~ % chktex 39 (expl3 spacing)
        oneside,~classic,~and~wordtemplate. }
  }
\ExplSyntaxOff
\DeclareKeys{
  thesis.code = \renewcommand\bsu@doctype{thesis},
  dissertation.code = \renewcommand\bsu@doctype{dissertation},
  project.code = \renewcommand\bsu@doctype{project report},
  proposal.code = \bsu@proposaltrue,
  twoside.code = \renewcommand\bsu@sides{twoside},
  oneside.code = \renewcommand\bsu@sides{oneside},
  classic.code = \bsu@classictrue,
  wordtemplate.code = \bsu@classicfalse,
  unknown.code = \bsu@unknownoption,
}
\ProcessKeyOptions

\LoadClass[12pt,letterpaper,\bsu@sides,openany]{book}

\IfDocumentMetadataTF{}{%
  \ClassError{bsu-cs}{Missing \string\DocumentMetadata}{%
    Put \string\DocumentMetadata{lang=en-US, pdfstandard=ua-2, tagging=on}
    before \string\documentclass\space so the PDF is tagged and
    accessible.}}

%% Fonts: a Times-style serif for text and math (Graduate College requires a
%% 12 pt serif font and prefers Times New Roman), or Latin Modern, the
%% OpenType version of Computer Modern, by default. amsmath
%% must come before unicode-math.

\RequirePackage{amsmath}
\RequirePackage{fontspec}
\RequirePackage{unicode-math}
\ifbsu@classic
  \setmainfont{Latin Modern Roman}
  % By file name, so MiKTeX installs lm-math on the fly. It does not fetch a
  % font package for a name lookup, and lm-math is not in a basic install.
  \setmathfont{latinmodern-math.otf}
  \setmonofont{Latin Modern Mono}
\else
  \setmainfont{TeX Gyre Termes}
  \setmathfont{TeX Gyre Termes Math}
  \setmonofont{Latin Modern Mono}[Scale=MatchLowercase]
\fi

%% Page layout: 1.5 in binding margin, 1 in elsewhere. Page numbers sit
%% 0.5 in from the page edge, as in the Word template.

\RequirePackage[letterpaper, inner=1.5in, outer=1in, top=1in, bottom=1in,
  headheight=15pt, headsep=\dimexpr 0.5in-15pt\relax, footskip=0.5in]{geometry}

%% Double spacing with a half-inch first-line indent.

\RequirePackage{setspace}
\doublespacing
\setlength\parindent{0.5in}
\setlength\parskip{0pt}
\raggedbottom

%% Graphics, landscape pages, and links.

\RequirePackage{graphicx}
% An image without alt text is an error, not a warning: the tagging code
% would otherwise use the file name, which passes validators but tells a
% screen reader user nothing. Use the artifact key for decorative images.
\ExplSyntaxOn
\msg_redirect_name:nnn { tag } { alt-text-missing } { error }
\ExplSyntaxOff
\RequirePackage{pdflscape}
% pdflscape turns every landscape page the same way, so with twoside the
% 1.5 in binding margin ends up at the bottom of even pages. The Graduate
% College wants it at the top, so turn even pages the other way and set
% each page's /Rotate to match.
\ExplSyntaxOn
\hook_gremove_code:nn { env/landscape/begin } { pdflscape }
\hook_gremove_code:nn { env/landscape/after } { pdflscape }
\cs_gset_protected:Npn \LS@rot
  {
    \bool_lazy_and:nnTF
      { \legacy_if_p:n { @twoside } } { \int_if_even_p:n { \c@page } }
      { \tl_set:Nn \l_tmpa_tl { -90 } \tl_set:Nn \l_tmpb_tl { 270 } }
      { \tl_set:Nn \l_tmpa_tl { 90 } \tl_set:Nn \l_tmpb_tl { 90 } }
    \setbox \@outputbox \vbox
      {
        \pdfmanagement_add:nne { ThisPage } { Rotate } { \l_tmpb_tl }
        \hbox { \rotatebox { \l_tmpa_tl } { \box \@outputbox } }
      }
  }
\ExplSyntaxOff
\RequirePackage{xcolor}
\RequirePackage{hyperref}
\hypersetup{hidelinks, pdfdisplaydoctitle=true, bookmarksnumbered=false}

%% Page styles: small Roman numerals centered at the bottom in the front
%% matter, Arabic numerals in the outer top corner after that. Chapter
%% opening pages use the same style.

\RequirePackage{fancyhdr}
\renewcommand\headrulewidth{0pt}
\renewcommand\footrulewidth{0pt}
% Main matter page numbers go in the outer top corner: right on odd pages
% and left on even pages when two sided, and always right when one sided.
\newcommand\bsu@mainhead{%
  \fancyhf{}%
  \if@twoside\fancyhead[RO,LE]{\thepage}\else\fancyhead[R]{\thepage}\fi}
\fancypagestyle{bsufront}{\fancyhf{}\fancyfoot[C]{\thepage}}
\fancypagestyle{bsumain}{\bsu@mainhead}

\renewcommand\frontmatter{%
  \cleardoublepage
  \@mainmatterfalse
  \pagenumbering{roman}%
  \pagestyle{bsufront}%
  \fancypagestyle{plain}{\fancyhf{}\fancyfoot[C]{\thepage}}}
\renewcommand\mainmatter{%
  \cleardoublepage
  \@mainmattertrue
  \pagenumbering{arabic}%
  \pagestyle{bsumain}%
  \fancypagestyle{plain}{\bsu@mainhead}}
\renewcommand\backmatter{\clearpage}

% Pages left blank to start the main text on a right-hand page get no number.
\renewcommand\cleardoublepage{%
  \clearpage
  \if@twoside\ifodd\c@page\else
    \hbox{}\thispagestyle{empty}\newpage
  \fi\fi}

%% Document information ------------------------------------------------------

\newcommand\bsu@title{}
\newcommand\bsu@pdftitle{}
\newcommand\bsu@author{}
% \title[plain text for the PDF properties]{Title}. The optional argument is
% for titles with math or commands that do not make sense as plain text.
\RenewDocumentCommand\title{o m}{%
  \renewcommand\bsu@title{#2}%
  \IfValueTF{#1}{\renewcommand\bsu@pdftitle{#1}}{\renewcommand\bsu@pdftitle{#2}}}
\RenewDocumentCommand\author{m}{\renewcommand\bsu@author{#1}}
\newcommand\bsu@degree{Master of Science}
\NewDocumentCommand\degree{m}{\renewcommand\bsu@degree{#1}}
\newcommand\bsu@major{Computer Science}
\NewDocumentCommand\major{m}{\renewcommand\bsu@major{#1}}
\newcommand\bsu@gradmonth{May}
\NewDocumentCommand\graduationMonth{m}{\renewcommand\bsu@gradmonth{#1}}
\newcommand\bsu@gradyear{\the\year}
\NewDocumentCommand\graduationYear{m}{\renewcommand\bsu@gradyear{#1}}
\newcommand\bsu@defensedate{}
\NewDocumentCommand\defenseDate{m}{\renewcommand\bsu@defensedate{#1}}
\newcommand\bsu@department{Computer Science}
\NewDocumentCommand\department{m}{\renewcommand\bsu@department{#1}}

% Committee: \advisor{Name, Ph.D.} then one \committeeMember{Name, Ph.D.}
% per member, in order. Optional arguments change the role.
\newcommand\bsu@chair{}
\newcommand\bsu@chairrole{Chair, Supervisory Committee}
\NewDocumentCommand\advisor{O{Chair, Supervisory Committee} m}{%
  \renewcommand\bsu@chair{#2}\renewcommand\bsu@chairrole{#1}}
\newcommand\bsu@members{}
\NewDocumentCommand\committeeMember{O{Member, Supervisory Committee} m}{%
  \g@addto@macro\bsu@members{\bsu@committeeline{#2}{#1}}}

% Copyright page: all rights reserved unless \license is given.
\newcommand\bsu@licensename{}
\newcommand\bsu@licenselogo{}
% \license[logo file]{Creative Commons Attribution-NonCommercial 4.0
% International License}
\NewDocumentCommand\license{o m}{%
  \renewcommand\bsu@licensename{#2}%
  \IfValueT{#1}{\renewcommand\bsu@licenselogo{#1}}}

\AtBeginDocument{%
  \hypersetup{pdftitle={\bsu@pdftitle}, pdfauthor={\bsu@author}}}

\ExplSyntaxOn
\cs_new:Npn \bsu@Doctypecap { \text_titlecase_first:n { \bsu@doctype } }
\ExplSyntaxOff
\newcommand\bsu@Doctype{%
  \ifbsu@proposal \bsu@doctype\space proposal\else \bsu@doctype\fi}

%% Title, copyright, and approval pages ---------------------------------------
%
% \maketitle builds all three. They count as pages i, ii, and iii but show
% no number, so the dedication is page iv. A proposal gets a title page and
% an acceptance page instead.

% Warn about information the front pages need but that was never given.
\newcommand\bsu@require[2]{%
  \ifx#1\@empty
    \ClassWarningNoLine{bsu-cs}{No \string#2 given; the front pages need it}%
  \fi}
\renewcommand\maketitle{%
  \bsu@require\bsu@title\title
  \bsu@require\bsu@author\author
  \bsu@require\bsu@chair\advisor
  \ifbsu@proposal\else\bsu@require\bsu@defensedate\defenseDate\fi
  \bsu@titlepage
  \ifbsu@proposal
    \bsu@proposalpage
  \else
    \bsu@copyrightpage
    \bsu@approvalpage
  \fi}

\newcommand\bsu@titlepage{%
  \thispagestyle{empty}%
  {\centering
    \vspace*{65pt}% capitals of the title start 2.25 in from the top
    % Tag the title as the document's Title so screen readers announce it.
    \tagstructbegin{tag=Title}%
    {\ifbsu@classic\bfseries\fi\MakeUppercase{\bsu@title}\par}
    \tagstructend
    by\par
    \bsu@author\par
    \vspace{1.95in}%
    A \bsu@Doctype\par
    submitted in partial fulfillment\par
    of the requirements for the degree of\par
    \bsu@degree\ in \bsu@major\par
    \vspace{0.33in}%
    Boise State University\par
    \vspace{0.33in}%
    \bsu@gradmonth\ \bsu@gradyear\par}
  \clearpage}

\newcommand\bsu@copyrightpage{%
  \thispagestyle{empty}%
  \begin{center}
    \vspace*{\fill}%
    \ifx\bsu@licensename\@empty
      \textcopyright\ \bsu@gradyear\par
      \bsu@author\par
      ALL RIGHTS RESERVED\par
    \else
      \ifx\bsu@licenselogo\@empty\else
        \includegraphics[height=0.4in, alt={\bsu@licensename}]
          {\bsu@licenselogo}\par
      \fi
      \textcopyright\ \bsu@gradyear\par
      \bsu@author\par
      SOME RIGHTS RESERVED\par
      \vspace{\baselineskip}%
      {\singlespacing This work is licensed under a\\
        \bsu@licensename.\par}%
    \fi
  \end{center}
  \clearpage}

% Approval page, laid out as in the Word template: single spaced, the first
% two lines in 14 pt (the second bold), the title in a paragraph that hangs
% at 2 in, and the date and committee roles at a tab 3 in from the margin.
% A name and its role. Either one wraps within its column if it is long.
\newcommand\bsu@committeeline[2]{%
  \par\noindent
  \parbox[t]{3in}{\raggedright\hangindent=1em #1}%
  \parbox[t]{\dimexpr\linewidth-3in\relax}{\raggedright\hangindent=1em #2}%
  \par}

\newcommand\bsu@approvalpage{%
  \thispagestyle{empty}%
  \begin{singlespace}
    \setlength\parskip{12pt}%
    % Room to stretch, so long names do not stick out into the margin. The
    % text here comes from the student's name, title, and committee, so a
    % loose line depends on them; do not report loose lines on this page.
    \setlength\emergencystretch{3em}%
    \hbadness\@M
    {\centering
      {\fontsize{14}{17}\selectfont
        BOISE STATE UNIVERSITY GRADUATE COLLEGE\par}\vspace{12pt}
      {\fontsize{14}{17}\selectfont\bfseries
        DEFENSE COMMITTEE AND FINAL READING APPROVALS\par}\vspace{12pt}
      of the \bsu@doctype\ submitted by\par\vspace{12pt}
      \bsu@author\par\vspace{12pt}}
    % Justified with no hyphenation, as in the Word template.
    {\setlength\leftskip{2in}\hyphenpenalty\@M\exhyphenpenalty\@M
      \noindent\hspace*{-2in}%
      \makebox[2in][l]{\bsu@Doctypecap\ Title:}%
      \bsu@title\par}
    \noindent\makebox[3in][l]{Date of Final Oral Examination:}%
      \bsu@defensedate\par
    \noindent The following individuals read and discussed the
    \bsu@doctype\ submitted by student \bsu@author, and they evaluated the
    student's presentation and response to questions during the final oral
    examination. They found that the student passed the final oral
    examination.\par
    \bsu@committeeline{\bsu@chair}{\bsu@chairrole}%
    \bsu@members
    \noindent The final reading approval of the \bsu@doctype\ was granted by
    \bsu@chair, Chair of the Supervisory Committee. The \bsu@doctype\ was
    approved by the Graduate College.\par
  \end{singlespace}
  \clearpage}

\newcommand\bsu@proposalpage{%
  \thispagestyle{empty}%
  \begin{singlespace}
    \setlength\parskip{12pt}%
    \begin{center}
      BOISE STATE UNIVERSITY\par
      DEPARTMENT OF \MakeUppercase{\bsu@department}\par\vspace{12pt}
      \MakeUppercase{\bsu@Doctype} ACCEPTANCE\par
    \end{center}
    \noindent Student: \bsu@author\par
    \noindent Title: \bsu@title\par
    \noindent Date of proposal defense: \bsu@defensedate\par
    \noindent The committee below accepted this proposal.\par
    \begingroup
      % Each member signs on a line above their name.
      \renewcommand\bsu@committeeline[2]{%
        \par\vspace{24pt}\noindent\hspace*{0.5in}\rule{3in}{0.4pt}\par
        \vspace{-12pt}\noindent\hspace*{0.5in}##1, ##2\par}%
      \bsu@committeeline{\bsu@chair}{\bsu@chairrole}%
      \bsu@members
    \endgroup
  \end{singlespace}
  \clearpage}

%% Chapter headings ----------------------------------------------------------
%
% Chapter and front matter headings are centered, in capitals, and start a
% new page 2 in from the top. Chapters read "CHAPTER ONE: TITLE".

\renewcommand\chaptername{Chapter}
\renewcommand\appendixname{Appendix}
\renewcommand\contentsname{Table of Contents}
\renewcommand\listfigurename{List of Figures}
\renewcommand\listtablename{List of Tables}
\renewcommand\bibname{References}

% Chapter numbers in words, as in the Word template: One, ..., Twenty-One,
% ..., Ninety-Nine. Expandable, since it goes into the table of contents.
\ExplSyntaxOn
\cs_new:Npn \__bsu_word_small:n #1
  {
    \int_case:nn {#1}
      {
        {0}{Zero} {1}{One} {2}{Two} {3}{Three} {4}{Four} {5}{Five}
        {6}{Six} {7}{Seven} {8}{Eight} {9}{Nine} {10}{Ten} {11}{Eleven}
        {12}{Twelve} {13}{Thirteen} {14}{Fourteen} {15}{Fifteen}
        {16}{Sixteen} {17}{Seventeen} {18}{Eighteen} {19}{Nineteen}
      }
  }
\cs_new:Npn \__bsu_word_tens:n #1
  {
    \int_case:nn {#1}
      {
        {2}{Twenty} {3}{Thirty} {4}{Forty} {5}{Fifty} {6}{Sixty}
        {7}{Seventy} {8}{Eighty} {9}{Ninety}
      }
  }
\cs_new:Npn \bsu@numberword #1
  {
    \int_compare:nNnTF {#1} < { 20 }
      { \__bsu_word_small:n {#1} }
      {
        \int_compare:nNnTF {#1} < { 100 }
          {
            \__bsu_word_tens:n { \int_div_truncate:nn {#1} { 10 } }
            \int_compare:nNnF { \int_mod:nn {#1} { 10 } } = { 0 }
              { - \__bsu_word_small:n { \int_mod:nn {#1} { 10 } } } % chktex 8 (Twenty-One)
          }
          { \int_eval:n {#1} }
      }
  }
\ExplSyntaxOff

% Text that comes before the title of the chapter, also used in the table of
% contents.
\newcommand\bsu@chapterprefix[1]{\chaptername\ \bsu@numberword{#1}: }

\newlength\bsu@headdrop
% Measured so the capitals of the heading start 2 in from the top of the
% page with double spacing.
\setlength\bsu@headdrop{46.5pt}

\renewcommand\@makechapterhead[1]{%
  \vspace*{\bsu@headdrop}%
  {\centering\normalfont
    \MakeUppercase{\bsu@chapterprefix{\c@chapter}#1}\par}}
\renewcommand\@makeschapterhead[1]{%
  \vspace*{\bsu@headdrop}%
  {\centering\normalfont\MakeUppercase{#1}\par}}
% Classic: bold, with "CHAPTER 1" (or "APPENDIX A") on its own line above
% the title, and a blank line under the heading.
\ifbsu@classic
  \renewcommand\@makechapterhead[1]{%
    \vspace*{\bsu@headdrop}%
    {\centering\normalfont\bfseries
      \MakeUppercase{\chaptername\ \thechapter}\par
      \vspace{\baselineskip}%
      \MakeUppercase{#1}\par}%
    \vspace{\baselineskip}}
  \renewcommand\@makeschapterhead[1]{%
    \vspace*{\bsu@headdrop}%
    {\centering\normalfont\bfseries\MakeUppercase{#1}\par}%
    \vspace{\baselineskip}}
\fi

% Front matter heading listed in the table of contents.
\newcommand\bsu@frontheading[1]{%
  \chapter*{#1}%
  \addcontentsline{toc}{chapter}{#1}}

%% Other headings, as in the Word template:
%%   \section        centered, bold
%%   \subsection     left aligned, underlined
%%   \subsubsection  underlined, indented once
%%   \paragraph      underlined, indented twice
%% Headings are not numbered.

\setcounter{secnumdepth}{0}
\setcounter{tocdepth}{1}

% Underline that allows line breaks and math, from lua-ul.
\RequirePackage{lua-ul}

\renewcommand\section{\@startsection{section}{1}{\z@}{\z@}{1sp}%
  {\normalfont\centering\bfseries}}
\newcommand\bsu@@subsection{\@startsection{subsection}{2}{\z@}{\z@}{1sp}%
  {\normalfont\raggedright}}
% Word indents only the first line of Heading 5, and Heading 6 has a 0.5 in
% left indent plus a 0.5 in first line. \@startsection would hang every line
% at its indent, so these put the indent in the heading text instead.
\newcommand\bsu@@subsubsection{\@startsection{subsubsection}{3}{\z@}{\z@}%
  {1sp}{\normalfont\raggedright}}
\newcommand\bsu@@paragraph{\@startsection{paragraph}{4}{\z@}{\z@}{1sp}%
  {\normalfont\raggedright\setlength\leftskip{0.5in}}}

% Wrap the lower headings so the title is underlined in the text but not in
% the table of contents or the PDF bookmarks.
% #2 is the first-line indent.
\newcommand\bsu@ulheading[5]{%
  \IfBooleanTF{#3}%
    {#1*{\hspace*{#2}\underLine{#5}}}%
    {#1[\IfValueTF{#4}{#4}{#5}]{\hspace*{#2}\underLine{#5}}}}
\RenewDocumentCommand\subsection{s o m}{%
  \bsu@ulheading\bsu@@subsection{\z@}{#1}{#2}{#3}}
\RenewDocumentCommand\subsubsection{s o m}{%
  \bsu@ulheading\bsu@@subsubsection{0.5in}{#1}{#2}{#3}}
\RenewDocumentCommand\paragraph{s o m}{%
  \bsu@ulheading\bsu@@paragraph{0.5in}{#1}{#2}{#3}}

% Classic: numbered, bold, and left aligned, as in the standard book class,
% with sections and subsections in the table of contents.
\ifbsu@classic
  \setcounter{secnumdepth}{2}
  \setcounter{tocdepth}{2}
  \renewcommand\section{\@startsection{section}{1}{\z@}%
    {-1ex\@plus -.5ex\@minus -.2ex}{1sp}{\normalfont\large\bfseries}}
  \renewcommand\subsection{\@startsection{subsection}{2}{\z@}%
    {-1ex\@plus -.5ex\@minus -.2ex}{1sp}{\normalfont\bfseries}}
  \renewcommand\subsubsection{\@startsection{subsubsection}{3}{\z@}%
    {-1ex\@plus -.5ex\@minus -.2ex}{1sp}{\normalfont\bfseries}}
  \renewcommand\paragraph{\@startsection{paragraph}{4}{\z@}%
    {1ex\@plus .5ex\@minus .2ex}{-1em}{\normalfont\bfseries}}
\fi

%% Front matter sections -----------------------------------------------------

\newenvironment{dedication}{\bsu@frontheading{Dedication}}{\clearpage}
\newenvironment{acknowledgments}{\bsu@frontheading{Acknowledgments}}{\clearpage}
\newenvironment{autobiography}
  {\bsu@frontheading{Autobiographical Sketch}}{\clearpage}
\newenvironment{aidisclosure}
  {\bsu@frontheading{AI Use Disclosure Statement}}{\clearpage}
\newenvironment{abstract}{\bsu@frontheading{Abstract}}{\clearpage}

% List of abbreviations: \item[BSU] Boise State University. The abbreviation
% starts at the margin and the definition at 1.5 in, as in the Word template.
% The list of symbols works the same way: \item[$\lambda$] wavelength.
\newcommand\bsu@termlist[1]{%
  \bsu@frontheading{#1}%
  \begin{list}{}{%
    \setlength\leftmargin{1.5in}\setlength\labelwidth{1.5in}%
    \setlength\itemindent{0pt}%
    \setlength\labelsep{0pt}\setlength\itemsep{0pt}%
    \setlength\parsep{0pt}\setlength\topsep{0pt}%
    \renewcommand\makelabel[1]{\makebox[\labelwidth][l]{##1}}}}
\newenvironment{abbreviations}
  {\bsu@termlist{List of Abbreviations}}{\end{list}\clearpage}
\newenvironment{symbols}
  {\bsu@termlist{List of Symbols}}{\end{list}\clearpage} % chktex 10 (list opened in \bsu@termlist)

%% Table of contents and lists of figures and tables -------------------------

\renewcommand\tableofcontents{%
  \chapter*{\contentsname}%
  \@starttoc{toc}%
  \clearpage}
\renewcommand\listoftables{%
  \bsu@frontheading{\listtablename}%
  \@starttoc{lot}%
  \clearpage}
\renewcommand\listoffigures{%
  \bsu@frontheading{\listfigurename}%
  \@starttoc{lof}%
  \clearpage}

\renewcommand\@pnumwidth{2.5em}
\renewcommand\@tocrmarg{3.5em}

% One line of the table of contents or a list of figures or tables:
% {level}{indent}{hanging indent}{text}{page}. It follows the kernel's
% \@dottedtocline, including its tagging hooks, but places the text by
% explicit skips.
\newcommand\bsu@tocline[5]{%
  \ifnum #1>\c@tocdepth \else
    \vskip \z@ \@plus.2\p@
    {\leftskip\dimexpr #2+#3\relax \rightskip\@tocrmarg
     \parfillskip -\rightskip \parindent\z@ \interlinepenalty\@M
     \noindent\hskip -#3\relax
     \UseHookWithArguments{contentsline/text/before}{4}%
       {#1}{#4}{#5}{\@contentsline@destination}%
     #4%
     \UseHookWithArguments{contentsline/text/after}{4}%
       {#1}{#4}{#5}{\@contentsline@destination}%
     \nobreak
     \UseTaggingSocket{toc/leaders/before}\SuspendTagging{toc/leaders}%
     \leaders\hbox{$\m@th\mkern\@dotsep mu\hbox{.}\mkern\@dotsep mu$}\hfill
     \ResumeTagging{toc/leaders}\UseTaggingSocket{toc/leaders/after}%
     \nobreak
     \hb@xt@\@pnumwidth{\hfil\normalfont\normalcolor
       \UseHookWithArguments{contentsline/page/before}{4}%
         {#1}{#4}{#5}{\@contentsline@destination}%
       #5%
       \UseHookWithArguments{contentsline/page/after}{4}%
         {#1}{#4}{#5}{\@contentsline@destination}}%
     \par}%
  \fi}

% Split an entry "\numberline{1.2}Text" and pass {1.2}{Text} to #1; an
% entry without a number passes {}{Text}.
\newcommand\bsu@relaxtok{\relax}
\newcommand\bsu@splitentry[2]{\bsu@split@a{#1}#2\numberline\relax\@nil}
\long\def\bsu@split@a#1#2\numberline#3#4\@nil{%
  \def\bsu@tmp{#3}%
  \ifx\bsu@tmp\bsu@relaxtok
    \expandafter\@firstoftwo\else\expandafter\@secondoftwo\fi
  {#1{}{#2}}{\bsu@split@b{#1}{#3}#4\@nil}}
\long\def\bsu@split@b#1#2#3\numberline\relax\@nil{#1{#2}{#3}}

% Chapters and front matter headings are indented 0.5 in, sections 1 in.
% Chapter entries are in capitals and read "CHAPTER ONE: TITLE".
\renewcommand*\l@chapter[2]{\bsu@splitentry{\bsu@chapterline{#2}}{#1}}
\newcommand\bsu@chapterline[3]{%
  \bsu@tocline{0}{0.5in}{0pt}%
    {\MakeUppercase{\ifx\relax#2\relax\else\bsu@chapterprefix{#2}\fi#3}}{#1}}
\renewcommand*\l@section{\bsu@tocline{1}{1in}{0pt}}

% Lists of tables and figures: "Table 1.1" then the title at 1 in.
\renewcommand*\l@figure[2]{\bsu@splitentry{\bsu@floatline\figurename{#2}}{#1}}
\renewcommand*\l@table[2]{\bsu@splitentry{\bsu@floatline\tablename{#2}}{#1}}
\newcommand\bsu@floatline[4]{%
  \bsu@tocline{1}{0pt}{1in}{\makebox[1in][l]{#1~#3}#4}{#2}}

% Classic: entries are numbered ("1.2  Title") and blue. Chapter and front
% matter entries are bold, with front matter in capitals. Only the table of
% contents and the lists are blue; links in the text stay black, since a
% link marked by color alone does not stand out enough from black text.
\ifbsu@classic
  \definecolor{bsutoclink}{rgb}{0,0,1}
  % {level}{indent}{number width}{font}{page}{number}{text}
  \newcommand\bsu@classicline[7]{%
    \bsu@tocline{#1}{#2}{#3}%
      {{#4\color{bsutoclink}\makebox[#3][l]{#6}#7}}{{#4#5}}}
  \renewcommand*\l@chapter[2]{%
    \addvspace{0.5\baselineskip}%
    \bsu@splitentry{\bsu@classicchapter{#2}}{#1}}
  \newcommand\bsu@classicchapter[3]{%
    \ifx\relax#2\relax
      \bsu@classicline{0}{0pt}{0pt}{\bfseries}{#1}{}{\MakeUppercase{#3}}%
    \else
      \bsu@classicline{0}{0pt}{1.5em}{\bfseries}{#1}{#2}{#3}%
    \fi}
  \renewcommand*\l@section[2]{%
    \bsu@splitentry{\bsu@classicline{1}{1.5em}{2.3em}{}{#2}}{#1}}
  \renewcommand*\l@subsection[2]{%
    \bsu@splitentry{\bsu@classicline{2}{3.8em}{3.2em}{}{#2}}{#1}}
  \renewcommand*\l@figure[2]{%
    \bsu@splitentry{\bsu@classicline{1}{0pt}{2.3em}{}{#2}}{#1}}
  \let\l@table\l@figure
\fi

%% Captions: bold. Figure captions are centered and go below the figure.
%% Table captions are left aligned, go above the table, and put the title at
%% 1 in with a hanging indent, as in the Word template.

\setlength\abovecaptionskip{6pt}
\setlength\belowcaptionskip{6pt}
\newcommand\bsu@figuretype{figure}
% The tagging code defines \@makecaption at the start of the document, so
% this replaces it after that, keeping its tagging sockets.
\AddToHook{begindocument/end}{%
  \long\def\@makecaption#1#2{%
    \vskip\abovecaptionskip
    \UseTaggingSocket{caption/begin}{\@current@float@struct}%
    {\normalfont\bfseries\singlespacing
      \ifbsu@classic
        % Classic: "Figure 1.1: Title", centered.
        \centering
        \UseTaggingSocket{caption/label/begin}%
        #1:%
        \UseTaggingSocket{caption/label/end}%
        \space
      \else\ifx\@captype\bsu@figuretype
        % Figure: centered, with a space after the number.
        \centering
        \UseTaggingSocket{caption/label/begin}%
        #1%
        \UseTaggingSocket{caption/label/end}%
        \quad
      \else
        % Table: left aligned, the title at 1 in with a hanging indent.
        \raggedright\setlength\leftskip{1in}%
        \UseTaggingSocket{caption/label/begin}%
        \noindent\hspace*{-1in}\makebox[1in][l]{#1}%
        \UseTaggingSocket{caption/label/end}%
      \fi\fi
      \UseTaggingSocket{para/begin}%
      #2\par}%
    \UseTaggingSocket{caption/end}%
    \vskip\belowcaptionskip}}

% Single spacing inside tables, and in table floats so the caption sits
% right above the table.
\AddToHook{env/tabular/begin}{\singlespacing}
\AddToHook{env/table/begin}{\singlespacing}
% Classic: tables are centered under their centered captions. This goes in
% \@floatboxreset, since a float resets the alignment after the env hooks.
\ifbsu@classic
  \newcommand\bsu@tabletype{table}
  \g@addto@macro\@floatboxreset{\ifx\@captype\bsu@tabletype\centering\fi}
\fi

% longtable: single spaced, aligned left (centered in the classic look), and
% captioned like other tables. This replaces the tagging code's version of
% \LT@makecaption and keeps its tagging steps.
\AddToHook{env/longtable/begin}{\singlespacing}
\def\bsu@LTmakecaption#1#2#3{%
  \LT@mcol\LT@cols{\ifbsu@classic c\else @{}l@{}\fi}{%
    \ifcsname l__socket_tagsupport/parbox/before_plug_str\endcsname
      \AssignTaggingSocketPlug{parbox/before}{noop}%
      \AssignTaggingSocketPlug{parbox/after}{noop}%
    \fi
    \hbox to\z@{\ifbsu@classic\hss\fi\parbox[t]{\linewidth}{%
      \reset@font\bfseries
      \ifbsu@classic
        \centering\noindent#1{#2: }#3%
      \else
        \raggedright\setlength\leftskip{1in}%
        \noindent#1{\hspace*{-1in}\makebox[1in][l]{#2}}#3%
      \fi
      \endgraf\vskip\baselineskip}%
    \hss}}}
% Done at \begin{document}, after the tagging code has patched longtable.
\AddToHook{begindocument/before}{%
  \@ifpackageloaded{longtable}{%
    \ifbsu@classic\else\setlength\LTleft{\z@}\setlength\LTright{\fill}\fi
    \let\LT@makecaption\bsu@LTmakecaption}{}}

% Code: the kernel's verbatim environment is fully tagged (each line becomes a
% code line), unlike listings or minted. Set it single spaced in smaller type.
\newcommand\bsu@codestyle{%
  \singlespacing\small\setlength\topsep{0pt}\setlength\partopsep{0pt}}
\AddToHook{env/verbatim/begin}{\bsu@codestyle}

% \begin{code}[placement]{Caption} ... \end{code}
% A figure holding verbatim code, with the caption below it. Put a \label in
% the caption to refer to it. The code is read up to \end{code}, the same way
% verbatim reads up to \end{verbatim}; then the verbatim and the figure are
% closed with \end so the tagging code sees ordinary environments.
\begingroup
  \catcode`|=0 \catcode`[=1 \catcode`]=2
  \catcode`\{=12 \catcode`\}=12 \catcode`\\=12
  |gdef|bsu@xcode#1\end{code}[#1|end[verbatim]|bsu@endcode|end[code]] % chktex 10
|endgroup
\newcommand\bsu@endcode{\caption{\bsu@codecaption}\end{figure}} % chktex 10
\NewDocumentEnvironment{code}{O{htbp} m}
  {\begin{figure}[#1]%
   \def\bsu@codecaption{#2}%
   \let\@xverbatim\bsu@xcode
   \begin{verbatim}}
  {}

% Classic: the code sits on a light gray background. The verbatim is set in
% a \vbox and then put on the gray in an \hbox, so no extra paragraph or
% box structure ends up around the code in the tags.
\ifbsu@classic
  \definecolor{bsucodebg}{gray}{0.94}
  \newsavebox\bsu@codebox
  \renewcommand\bsu@endcode{%
    \par\egroup
    \hbox{\fboxsep=4pt\colorbox{bsucodebg}{\box\bsu@codebox}}%
    \caption{\bsu@codecaption}\end{figure}} % chktex 10
  \RenewDocumentEnvironment{code}{O{htbp} m}
    {\begin{figure}[#1]%
     \def\bsu@codecaption{#2}%
     \setbox\bsu@codebox\vbox\bgroup
     \hsize=\dimexpr\linewidth-8pt\relax \linewidth=\hsize
     \let\@xverbatim\bsu@xcode
     \begin{verbatim}}
    {}
\fi

%% Appendices ------------------------------------------------------------------
%
% Each appendix gets a page with just "APPENDIX A", and the title (given to
% \chapter) starts the next page as a centered bold heading.

\NewCommandCopy\bsu@chapter\chapter
\ifbsu@classic
  % Classic: "APPENDIX A" and the title head the same page.
  \renewcommand\appendix{%
    \clearpage
    \setcounter{chapter}{0}%
    \renewcommand\chaptername{\appendixname}%
    \renewcommand\thechapter{\@Alph\c@chapter}%
    \renewcommand\theHchapter{appendix.\@Alph\c@chapter}}
\else
\renewcommand\appendix{%
  \clearpage
  \setcounter{chapter}{0}%
  \renewcommand\thechapter{\@Alph\c@chapter}%
  \renewcommand\theHchapter{appendix.\@Alph\c@chapter}%
  \RenewDocumentCommand\chapter{s o m}{\bsu@appendixchapter{##3}}}
\fi

\newcommand\bsu@appendixchapter[1]{%
  \clearpage
  \refstepcounter{chapter}%
  \addcontentsline{toc}{chapter}{\appendixname\ \thechapter}%
  \bsu@chapter*{\appendixname\ \thechapter}%
  \clearpage
  \section*{#1}%
  \addcontentsline{toc}{section}{#1}}

%% References -----------------------------------------------------------------
%
% natbib with bsu-chicago.bst gives author-date citations and references as
% in the Word template: \citep{key} for (Author 2011), \citet{key} for
% Author (2011). The list has a 0.5 in hanging indent, 1.5 line spacing, and
% 6 pt between entries, like Word's Bibliography style.
\RequirePackage{natbib}
\bibpunct{(}{)}{;}{a}{}{,}
\renewcommand\bibsection{\bsu@frontheading{\bibname}}
\renewcommand\bibfont{\onehalfspacing}
\setlength\bibhang{0.5in}
\setlength\bibsep{6pt}
% Classic: numbered citations in square brackets, [1] and Author [1].
\ifbsu@classic
  \setcitestyle{numbers,square,comma}
\fi

\endinput
