%{
    #include <iostream>
    #include <string>
    #include <bits/stdc++.h>
    using namespace std;
    #define SEQ -1
    #define EQUAL_EXP -2
    #define IF_EXP -3
    #define FUN_IDS -4
    #define FUN_CALL -5
    #define PARAM_LIST -6
    struct Node{
        int number=0;
        string id;
        bool boolean=false;
        int type=0;
        Node *right=nullptr;
        Node *left=nullptr;
    };
    struct Env;
    
    struct val{
        int type=0;
        int number=0;
        bool boolean=false;
        Node *function=nullptr;
        Env *env=nullptr;
    };
    struct Env{
        unordered_map<string,val> vars;
        Env *parent=nullptr;
    };
    Node *root=nullptr;

    Node *newnode(int n);
    Node *createnode(int type,Node *left,Node *right);
    Node *createbool(bool b);
    val dfs(Node *root);
    Node *createid(char *id);
    int yylex(void);
    void yyerror(const char *message);
    unordered_map<string,val> table;
    Env *local_env=nullptr;

%}

%union{
    int num;
    char *id;
    bool boolean;
    Node *node;
}
%token PLUS MINUS MULTIPLY DIVIDE MODULUS GREATER SMALLER EQUAL AND OR NOT DEFINE FUN IF LEFT RIGHT PRINT_NUM PRINT_BOOL
%token <id>ID
%token <num>NUM
%token <boolean>BOOL_VAL 
%token INVALID
%type <node> program stmt print_stmt exp exps num_op plus minus multiply divide modulus greater smaller equal and or not multi_exp equal_exp and_exp or_exp logical_op def_stmt fun_exp fun_ids
%type <node> variable fun_call if_exp ids params
%type <node> fun_body
%%
program :stmt{
            $$=$1;
            root=$$;
        }
        | program stmt{
            $$=createnode(SEQ,$1,$2);
            root=$$;
        };
stmt :exp|def_stmt|print_stmt;
print_stmt :LEFT PRINT_NUM exp RIGHT{
            $$=createnode(PRINT_NUM,$3,NULL);
            }
            |LEFT PRINT_BOOL exp RIGHT{
                $$=createnode(PRINT_BOOL,$3,NULL);
            };
exp :BOOL_VAL {$$=createbool($1);}
    |NUM {$$=newnode($1);}
    |variable
    |num_op {$$=$1;}
    |logical_op
    |fun_exp
    |fun_call
    |if_exp;
exps :exp {$$=$1;}
    |exps exp {$$=createnode(PLUS,$1,$2);}
multi_exp :exp {$$=$1;}
        |multi_exp exp {$$=createnode(MULTIPLY,$1,$2);}
equal_exp :exp {$$=createnode(EQUAL_EXP,$1,nullptr);}
        |exp equal_exp {$$=createnode(EQUAL_EXP,$1,$2);}
and_exp :exp {$$=$1;}
        |exp and_exp {$$=createnode(AND,$1,$2);}
or_exp :exp {$$=$1;}
        |exp or_exp {$$=createnode(OR,$1,$2);}

num_op: plus | minus | multiply | divide | modulus | greater | smaller | equal;
plus :LEFT PLUS exp exps RIGHT {$$=createnode(PLUS,$3,$4);}
minus :LEFT MINUS exp exp RIGHT {$$=createnode(MINUS,$3,$4);}
multiply :LEFT MULTIPLY exp multi_exp RIGHT {$$=createnode(MULTIPLY,$3,$4);}
divide :LEFT DIVIDE exp exp RIGHT {$$=createnode(DIVIDE,$3,$4);}
modulus :LEFT MODULUS exp exp RIGHT {$$=createnode(MODULUS,$3,$4);}
greater :LEFT GREATER exp exp RIGHT {$$=createnode(GREATER,$3,$4);}
smaller :LEFT SMALLER exp exp RIGHT {$$=createnode(SMALLER,$3,$4);}
equal :LEFT EQUAL exp equal_exp RIGHT {$$=createnode(EQUAL,$3,$4);}
logical_op :and|or|not
and :LEFT AND exp and_exp RIGHT{
        $$=createnode(AND,$3,$4);
}
or :LEFT OR exp or_exp RIGHT{
        $$=createnode(OR,$3,$4);
}
not :LEFT NOT exp RIGHT{
        $$=createnode(NOT,$3,NULL);
}
def_stmt :LEFT DEFINE variable exp RIGHT{
        $$=createnode(DEFINE,$3,$4);
}
variable : ID {$$=createid($1);};
if_exp :LEFT IF exp exp exp RIGHT {
    $$=createnode(IF,$3,createnode(IF_EXP,$4,$5));
}
fun_exp :LEFT FUN fun_ids fun_body RIGHT {
    $$=createnode(FUN,$3,$4);
}
fun_body : exp {
    $$=$1;
}
|def_stmt fun_body {
    $$=createnode(SEQ,$1,$2);
};
fun_ids :LEFT ids RIGHT{
    $$=$2;
}
ids :variable ids{
    $$=createnode(FUN_IDS,$1,$2);
}
|{
        $$=nullptr;
};

fun_call :LEFT fun_exp params RIGHT{
        $$=createnode(FUN_CALL,$2,$3);
}
| LEFT variable params RIGHT{
        $$=createnode(FUN_CALL,$2,$3);
}
params : exp params {
            $$=createnode(PARAM_LIST,$1,$2);
}
|{
            $$=nullptr;
};


%%
Node *newnode(int n){
    Node *node=new Node;
    node->number=n;
    node->type=NUM;
    return node;
}
Node *createid(char *id){
    Node *node=new Node;
    node->type=ID;
    node->id=id;
    return node;
}
Node *createnode(int type,Node *left,Node *right){
    Node *node=new Node;
    node->type=type;
    node->left=left;
    node->right=right;
    return node;
}
Node *createbool(bool b){
    Node *node=new Node;
    node->boolean=b;
    node->type=BOOL_VAL;
    return node;
}
string type_name(int type){
    switch(type){
        case NUM:
            return "number";
        case BOOL_VAL:
            return "boolean";
        case FUN:
            return "function";
        default:
            return "unknown";
    }
}
void check_type(int expect,int actual){
    if(expect!=actual){
        printf("Type Error: Expect '%s' but got '%s'.\n",
            type_name(expect).c_str(),
            type_name(actual).c_str());

        exit(1);
    }
}
val dfs(Node *root){
        val result;
        switch(root->type){
            case NUM:
                result.type=NUM;
                result.number=root->number;
                return result;
            case BOOL_VAL:
                result.type=BOOL_VAL;
                result.boolean=root->boolean;
                return result;
            case PLUS:{
                val left=dfs(root->left);
                val right=dfs(root->right);
                check_type(NUM,left.type);
                check_type(NUM,right.type);
                result.type=NUM;
                result.number=left.number+right.number;
                return result;
            }
            case MINUS:{
                val left=dfs(root->left);
                val right=dfs(root->right);
                check_type(NUM,left.type);
                check_type(NUM,right.type);
                result.type=NUM;
                result.number=left.number-right.number;
                return result;
            }
            case MULTIPLY:{
                val left=dfs(root->left);
                val right=dfs(root->right);
                check_type(NUM,left.type);
                check_type(NUM,right.type);
                result.type=NUM;
                result.number=left.number*right.number;
                return result;
            }
            case DIVIDE:{
                val left=dfs(root->left);
                val right=dfs(root->right);
                check_type(NUM,left.type);
                check_type(NUM,right.type);
                result.type=NUM;
                result.number=left.number/right.number;
                return result;
            }
            case MODULUS:{
                val left=dfs(root->left);
                val right=dfs(root->right);
                check_type(NUM,left.type);
                check_type(NUM,right.type);
                result.type=NUM;
                result.number=left.number%right.number;
                return result;
            }
            case GREATER:{
                val left=dfs(root->left);
                val right=dfs(root->right);
                check_type(NUM,left.type);
                check_type(NUM,right.type);
                result.type=BOOL_VAL;
                result.boolean=left.number>right.number;
                return result;
            }
            case SMALLER:{
                val left=dfs(root->left);
                val right=dfs(root->right);
                check_type(NUM,left.type);
                check_type(NUM,right.type);
                result.type=BOOL_VAL;
                result.boolean=left.number<right.number;
                return result;
            }

            case EQUAL:{
                val left=dfs(root->left);
                check_type(NUM,left.type);          
                result.type=BOOL_VAL;
                result.boolean=true;
                Node *p=root->right;
                while(p!=nullptr){
                    val right=dfs(p->left);
                    check_type(NUM,right.type);
                    if(left.number!=right.number){
                        result.boolean=false;
                    }
                    p=p->right;
                }
                return result;
            }
            case AND:{
                val left=dfs(root->left);
                val right=dfs(root->right);
                check_type(BOOL_VAL,left.type);
                check_type(BOOL_VAL,right.type);
                result.type=BOOL_VAL;
                result.boolean=left.boolean && right.boolean;
                return result;
            }
            case OR:{
                val left=dfs(root->left);
                val right=dfs(root->right);
                check_type(BOOL_VAL,left.type);
                check_type(BOOL_VAL,right.type);
                result.type=BOOL_VAL;
                result.boolean=left.boolean || right.boolean;
                return result;
            }
            case NOT:{
                val left=dfs(root->left);
                check_type(BOOL_VAL,left.type);
                result.type=BOOL_VAL;
                result.boolean=!left.boolean;
                return result;
            }
            case PRINT_NUM:{
                val left=dfs(root->left);
                check_type(NUM,left.type);
                printf("%d\n",left.number);
                return result;
            }
            case PRINT_BOOL:{
                val left=dfs(root->left);
                check_type(BOOL_VAL,left.type);
                if(left.boolean){
                    printf("#t\n");
                }
                else {
                    printf("#f\n");
                }
                return result;
            }
            case SEQ:{
                dfs(root->left);
                return dfs(root->right);
            }
            case DEFINE:{
                string name=root->left->id;
                val right=dfs(root->right);
                if(local_env!=nullptr){
                    local_env->vars[name]=right;
                }
                else{
                    table[name]=right;
                }
                return result;
            }
            case ID:{
                string name=root->id;
                Env *p=local_env;
                while(p!=nullptr){
                    if(p->vars.count(name)){
                        return p->vars[name];
                    }
                p=p->parent;
                }
                if(table.count(name)){
                    return table[name];
                }
            }
            case IF: {
                val left=dfs(root->left);
                check_type(BOOL_VAL,left.type);
                if(left.boolean){
                    return dfs(root->right->left);
                }
                else {
                    return dfs(root->right->right);
                }
            }
            case FUN:{
                result.type=FUN;
                result.function=root;
                result.env=local_env;
                return result;
            }
            case FUN_CALL:{
                val fun=dfs(root->left);
                check_type(FUN,fun.type);
                Node *function=fun.function;
                Node *p=function->left;
                Node *q=root->right;
                Env *new_env=new Env;
                new_env->parent=fun.env;
                while(p!=nullptr && q!=nullptr){
                    string name=p->left->id;
                    val value=dfs(q->left);
                    new_env->vars[name]=value;
                    p=p->right;
                    q=q->right;
                }   
                Env *backup=local_env;
                local_env=new_env;
                result=dfs(function->right);
                local_env=backup;
                return result;
            }
            }return result;
        }
void yyerror(const char *message){
    printf("syntax error\n");
    exit(1);
}
int main(int argc,char *argv[]){
    yyparse();
    dfs(root);
    return(0);
}