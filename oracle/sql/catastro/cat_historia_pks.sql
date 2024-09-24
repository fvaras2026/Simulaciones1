create or replace package avl_catastro.cat_historia as
    function select_predios(p_fecha date, p_rol varchar2) return sys_refcursor;
end cat_historia;
/
