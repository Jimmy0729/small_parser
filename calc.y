%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

void yyerror(const char *s);
int yylex(void);

/* Line counter: incremented in grammar rules after consuming '\n' */
int line_num = 1;

/* Stores the text of the most recently lexed token for error reporting */
char last_token[256] = "";

/* Set to 1 when an undefined variable is found; suppresses result printing */
int has_error = 0;

/* ---- Symbol table ---- */
#define MAX_VARS 100

typedef struct {
    char   name[64];
    double value;
} Variable;

Variable sym_table[MAX_VARS];
int num_vars = 0;

double get_var(const char *name, int *found) {
    int i;
    for (i = 0; i < num_vars; i++) {
        if (strcmp(sym_table[i].name, name) == 0) {
            *found = 1;
            return sym_table[i].value;
        }
    }
    *found = 0;
    return 0.0;
}

void set_var(const char *name, double value) {
    int i;
    for (i = 0; i < num_vars; i++) {
        if (strcmp(sym_table[i].name, name) == 0) {
            sym_table[i].value = value;
            return;
        }
    }
    if (num_vars < MAX_VARS) {
        strncpy(sym_table[num_vars].name, name, 63);
        sym_table[num_vars].name[63] = '\0';
        sym_table[num_vars].value = value;
        num_vars++;
    }
}
%}

%union {
    double  num;
    char   *str;
}

%token <num> NUMBER
%token <str> IDENTIFIER

%type <num> expr

%left  '+' '-'
%left  '*' '/'

%%

lines:
      /* empty */
    | lines line
    ;

line: '\n'
          { line_num++; }
    | IDENTIFIER '=' expr '\n'
          {
              if (!has_error) {
                  set_var($1, $3);
                  printf("%g\n", $3);
              }
              has_error = 0;
              free($1);
              line_num++;
          }
    | error '\n'
          { yyerrok; has_error = 0; line_num++; }
    ;

expr: NUMBER
          { $$ = $1; }
    | IDENTIFIER
          {
              int found;
              double val = get_var($1, &found);
              if (!found) {
                  fprintf(stderr, "Line %d: %s is undefined\n", line_num, $1);
                  has_error = 1;
                  $$ = 0.0;
              } else {
                  $$ = val;
              }
              free($1);
          }
    | expr '+' expr  { $$ = $1 + $3; }
    | expr '-' expr  { $$ = $1 - $3; }
    | expr '*' expr  { $$ = $1 * $3; }
    | expr '/' expr  { $$ = $1 / $3; }
    | '(' expr ')'   { $$ = $2; }
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Line %d: syntax error with token \"%s\"\n",
            line_num, last_token);
}

int main(void) {
    return yyparse();
}
