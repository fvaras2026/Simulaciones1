create user avl_calculo            identified by Avl123ABCDEF;
create user avl_catastro           identified by Avl123ABCDEF;
create user avl_eac                identified by Avl123ABCDEF;
create user avl_general            identified by Avl123ABCDEF;
create user avl_param              identified by Avl123ABCDEF;
create user avl_param_construccion identified by Avl123ABCDEF;
create user avl_param_terreno      identified by Avl123ABCDEF;
create user avl_proceso            identified by Avl123ABCDEF;
create user avl_stage              identified by Avl123ABCDEF;

alter user avl_calculo            quota 100M on data;
alter user avl_catastro           quota 100M on data;
alter user avl_eac                quota 100M on data;
alter user avl_general            quota 100M on data;
alter user avl_param              quota 100M on data;
alter user avl_param_construccion quota 100M on data;
alter user avl_param_terreno      quota 100M on data;
alter user avl_proceso            quota 100M on data;
alter user avl_stage              quota 100M on data;
