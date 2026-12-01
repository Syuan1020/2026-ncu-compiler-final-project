%option noyywrap
%{
#include <stdio.h>
#include <stdlib.h>
#include <stdbool.h>
struct Node;
#include "Parser.tab.h"
%}
separator [\t\n\r ]+ 
letter [a-z]
digit [0-9]
NUM 0|[1-9]{digit}*|-[1-9]{digit}*
ID {letter}({letter}|{digit}|"-")*
BOOL-VAL "#t"|"#f"

%%

"+" {return PLUS;}
"-" {return MINUS;}
"*" {return MULTIPLY;}
"/" {return DIVIDE;}
"mod" {return MODULUS;}
">" {return GREATER;}
"<" {return SMALLER;}
"=" {return EQUAL;}
"and" {return AND;}
"or" {return OR;}
"not" {return NOT;}
"define" {return DEFINE;}
"fun" {return FUN;}
"if" {return IF;}
"(" {return LEFT;}
")" {return RIGHT;}
"print-num"  {return PRINT_NUM;}
"print-bool" {return PRINT_BOOL;}
{NUM} {
     yylval.num=atoi(yytext);
     return NUM;
}
{ID} {
     char *substr = new char[yyleng + 1];
     for(int i=0;i<yyleng;i++){
        substr[i]=yytext[i];
     }
     substr[yyleng]='\0';
     yylval.id=substr;
     return ID;
}
{BOOL-VAL} {
    if(yytext[1]=='t'){
        yylval.boolean=true;
    }
    else 
    yylval.boolean=false;
     return BOOL_VAL;
}
{separator} {}
. {return INVALID;}
%%

