%{
#include "y.tab.h"
#include <stdlib.h>
#include <string.h>

extern char last_token[256];
%}

%%
[0-9]+(\.[0-9]+)?        {
    strncpy(last_token, yytext, 255);
    last_token[255] = '\0';
    yylval.num = atof(yytext);
    return NUMBER;
}
[a-zA-Z_][a-zA-Z0-9_]*  {
    strncpy(last_token, yytext, 255);
    last_token[255] = '\0';
    yylval.str = strdup(yytext);
    return IDENTIFIER;
}
[ \t]+                   { /* skip whitespace */ }
\n                       {
    strncpy(last_token, "\\n", 255);
    return '\n';
}
.                        {
    strncpy(last_token, yytext, 255);
    last_token[255] = '\0';
    return yytext[0];
}
%%

int yywrap(void) {
    return 1;
}
